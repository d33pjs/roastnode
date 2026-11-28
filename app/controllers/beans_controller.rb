class BeansController < ApplicationController
  INDEX_GROUPS = [
    { key: "open", statuses: %w[open] },
    { key: "stock", statuses: %w[stock] },
    { key: "finished", statuses: %w[finished used_up] },
    { key: "archived", statuses: %w[archived] }
  ].freeze

  before_action :authorize_workspace_write!, only: %i[new create edit update rating finish close open_bag reopen duplicate destroy roaster_suggestions coffee_history_suggestions]
  before_action :set_bean, only: %i[show edit update rating finish close open_bag reopen duplicate destroy]

  def index
    @beans = current_workspace.beans
      .left_joins(:brews)
      .includes(:primary_photo_record, :inventory_transfers_and_discards, photos_attachments: :blob)
      .select("beans.*, MAX(brews.occurred_at) AS latest_brew_at")
      .group("beans.id")
      .to_a
    @bean_brew_estimates = BeanBrewEstimate.for_bags(workspace: current_workspace, beans: @beans)
    @bean_groups = bean_index_groups(@beans)
  end

  def show
    prepare_show
  end

  def new
    @bean = current_workspace.beans.new
    prepare_record_links(@bean)
  end

  def roaster_suggestions
    query = params[:q].to_s.strip
    suggestions = roaster_name_suggestions_for(query)

    render json: { suggestions: suggestions }
  end

  def coffee_history_suggestions
    bean_id = params[:bean_id]
    raise ActionController::BadRequest unless bean_id.nil? || bean_id.is_a?(String) || bean_id.is_a?(Integer)

    bean = current_workspace.beans.find(bean_id) if bean_id.present?
    matches = CoffeeHistorySuggestions.new(workspace: current_workspace,
      name: params[:name], roaster_name: params[:roaster_name], bean:).call
    render json: { suggestions: matches.map do |match|
      source = match.fetch(:bean)
      { id: source.coffee_history_id,
        label: [ source.display_name, source.roast_date || source.purchased_on || source.created_at.to_date,
          t("beans.grind_states.#{source.grind_state}") ].join(" · "),
        bag_count: match.fetch(:bag_count) }
    end }
  end

  def edit
    prepare_record_links(@bean)
  end

  def create
    attributes = bean_params
    @coffee_history_choice = attributes.delete(:coffee_history_choice)
    photos = Array(attributes.delete(:photos)).reject(&:blank?)
    bag_status = extract_bag_status(attributes) || "stock"
    @bean = current_workspace.beans.new(attributes)
    @bean.apply_bag_status(bag_status)
    apply_coffee_history_choice

    created = with_workspace_activity(action: "bean.created", subject: -> { @bean }) do
      saved = @bean.save
      if saved
        @bean.photos.attach(photos) if photos.any?
        refresh_public_shares_for(@bean)
      end
      saved
    end

    if created
      redirect_to @bean, notice: t(".created")
    else
      prepare_record_links(@bean)
      render :new, status: :unprocessable_entity
    end
  end

  def update
    attributes = bean_params
    @coffee_history_choice = attributes.delete(:coffee_history_choice)
    photos = Array(attributes.delete(:photos)).reject(&:blank?)
    bag_status = extract_bag_status(attributes)
    previous_status = @bean.bag_status
    @bean.assign_attributes(attributes)
    unless @bean.apply_bag_status(bag_status)
      @bean.errors.add(:base, t(".discarded_empty"))
      prepare_record_links(@bean)
      return render :edit, status: :unprocessable_entity
    end
    apply_coffee_history_choice

    updated = with_workspace_activity(
      action: -> { bean_update_activity_action(previous_status) }, subject: @bean
    ) do
      saved = @bean.save
      if saved
        @bean.photos.attach(photos) if photos.any?
        refresh_public_shares_for(@bean)
      end
      saved
    end

    if updated
      redirect_to @bean, notice: t(".updated")
    else
      prepare_record_links(@bean)
      render :edit, status: :unprocessable_entity
    end
  end

  def rating
    normalized_rating = rating_bean_params[:rating].presence

    with_workspace_activity(action: "bean.updated", subject: @bean) do
      @bean.update!(rating: normalized_rating)
      refresh_public_shares_for(@bean)
      true
    end

    redirect_to @bean, notice: t(".updated")
  rescue ActiveRecord::RecordInvalid => error
    @bean.reload unless error.record.equal?(@bean)
    prepare_show
    render :show, status: :unprocessable_entity
  end

  def close
    with_workspace_activity(action: "bean.archived", subject: @bean) do
      @bean.archive!
      refresh_public_shares_for(@bean)
      true
    end
    redirect_to @bean, notice: t(".closed")
  end

  def open_bag
    if @bean.stock?
      with_workspace_activity(action: "bean.opened", subject: @bean) do
        @bean.open_bag!
        refresh_public_shares_for(@bean)
        true
      end
      redirect_back_or_to @bean, allow_other_host: false, notice: t(".opened")
    else
      redirect_to @bean, alert: t(".not_stock")
    end
  end

  def finish
    @leftover_destinations = BeanLeftoverTransfer.destinations(@bean)
    return render :finish unless request.patch?

    destination = params[:destination]
    raise ActionController::BadRequest unless destination.nil? || destination.is_a?(String) || destination.is_a?(Integer)
    if destination == "discard"
      BeanLeftoverDiscard.call(source: @bean, user: Current.user) { |source| refresh_public_shares_for(source) }
      return redirect_to @bean, notice: t(".discarded")
    end
    if destination.present?
      transferred_to = BeanLeftoverTransfer.new(source: @bean, destination:, user: Current.user).call do |source, target|
        refresh_public_shares_for(source)
        refresh_public_shares_for(target)
      end
      return redirect_to transferred_to, notice: t(".transferred")
    end

    with_workspace_activity(action: "bean.finished", subject: @bean) do
      @bean.finish!
      refresh_public_shares_for(@bean)
      true
    end
    redirect_to @bean, notice: t(".finished")
  rescue BeanLeftoverTransfer::InvalidTransfer
    render_leftover_error(t(".invalid_transfer"))
  rescue BeanLeftoverDiscard::NothingToDiscard
    render_leftover_error(t(".invalid_discard"))
  end

  def reopen
    reopened = with_workspace_activity(action: "bean.reopened", subject: @bean) do
      next false unless @bean.reopen!

      refresh_public_shares_for(@bean)
      true
    end
    if reopened
      redirect_to @bean, notice: t(".reopened")
    else
      redirect_to @bean, alert: t(".discarded_empty")
    end
  end

  def duplicate
    duplicate = nil
    with_workspace_activity(
      action: "bean.duplicated",
      subject: -> { duplicate },
      details: -> { { source_label: @bean.display_name } }
    ) do
      duplicate = @bean.duplicate_for_new_bag!
      true
    end
    redirect_to edit_bean_path(duplicate), notice: t(".duplicated")
  end

  def destroy
    _subject_label = Activity::Metadata.subject_label(@bean)
    with_workspace_activity(action: "bean.deleted", subject: @bean) do
      @bean.destroy_with_history!
      PublicBeanShareRefresher.refresh_comparisons_for(@bean)
      true
    end
    redirect_to beans_path, notice: t(".destroyed")
  end

  private
    DECIMAL_BEAN_FIELDS = %i[
      bag_size_grams
      remaining_grams
      roast_degree
      purchase_price
    ].freeze

    def set_bean
      @bean = current_workspace.beans.find(params[:id])
    end

    def rating_bean_params
      params.expect(bean: [ :rating ])
    end

    def prepare_show
      @bean_statistics = BeanStatistics.new(bean: @bean).call
      @grinder_tendency_first_brew = @bean.brews.espresso
        .includes(:grinder)
        .order(:occurred_at, :created_at)
        .first
      @grinder_setting_suggestions = load_grinder_setting_suggestions
    end

    def load_grinder_setting_suggestions
      return [] unless grinder_setting_suggestions_requested?

      GrinderSettingSuggestion.new(bean: @bean).call
    end

    def grinder_setting_suggestions_requested?
      params[:suggest_grinder].present? || @bean.duplicated_from_bean_id.blank?
    end

    def extract_bag_status(attributes)
      attributes.delete(:bag_status).presence_in(Bean::BAG_STATUSES)
    end

    def apply_coffee_history_choice
      return if @coffee_history_choice.blank?

      @bean.coffee_history = if @coffee_history_choice == "separate"
        current_workspace.coffee_histories.build
      else
        raise ActiveRecord::RecordNotFound unless @coffee_history_choice.match?(/\A[0-9]+\z/)

        current_workspace.coffee_histories.find(@coffee_history_choice)
      end
    end

    def bean_params
      choice = params.require(:bean)[:coffee_history_choice]
      raise ActionController::BadRequest unless choice.nil? || choice.is_a?(String)

      normalize_decimal_attributes(params.expect(bean: [
        :name,
        :coffee_history_choice,
        :roaster_name,
        :origin,
        :process,
        :roast_date,
        :roast_type,
        :grind_state,
        :roast_level,
        :roast_degree,
        :tasting_notes,
        :bag_size_grams,
        :remaining_grams,
        :opened_on,
        :bag_status,
        :blend_type,
        :decaffeinated,
        :purchase_source,
        :purchase_url,
        :coffee_origin_url,
        :purchased_on,
        :purchase_price,
        :rating,
        :notes,
        :continent,
        :country,
        :country_of_manufacturer,
        :region,
        :farm,
        :farmer,
        :elevation,
        :manufacturer,
        :variety,
        :harvested,
        :blend_percentage,
        :public_note,
        {
          photos: [],
          record_links_attributes: [ [ :id, :label, :url, :kind, :visibility, :position, :_destroy ] ]
        }
      ]), *DECIMAL_BEAN_FIELDS)
    end

    def prepare_record_links(record)
      record.prepare_record_links_for_form
    end

    def roaster_name_suggestions_for(query)
      return [] if query.blank?

      current_workspace.beans
        .where.not(roaster_name: [ nil, "" ])
        .where("roaster_name ILIKE ?", "%#{Bean.sanitize_sql_like(query)}%")
        .pluck(:roaster_name)
        .map { |name| name.to_s.strip }
        .reject(&:blank?)
        .uniq { |name| name.downcase }
        .sort_by(&:downcase)
        .first(8)
    end

    def refresh_public_shares_for(record)
      PublicBrewShareRefresher.refresh_for(record)
      PublicBeanShareRefresher.refresh_for(record)
    end

    def render_leftover_error(message)
      @bean.reload
      @leftover_destinations = BeanLeftoverTransfer.destinations(@bean)
      @leftover_error = message
      render :finish, status: :unprocessable_entity
    end

    def bean_update_activity_action(previous_status)
      current_status = @bean.bag_status
      return "bean.updated" if current_status == previous_status

      return "bean.opened" if previous_status == "stock" && current_status == "open"
      return "bean.reopened" if current_status == "open" && previous_status.in?(%w[finished used_up archived])
      return "bean.finished" if current_status == "finished"
      return "bean.used_up" if current_status == "used_up"
      return "bean.archived" if current_status == "archived"

      "bean.updated"
    end

    def bean_index_groups(beans)
      INDEX_GROUPS.filter_map do |group|
        grouped_beans = beans.select { |bean| group.fetch(:statuses).include?(bean.bag_status) }
        next if grouped_beans.empty?

        {
          key: group.fetch(:key),
          beans: sort_beans_for_index(group.fetch(:key), grouped_beans)
        }
      end
    end

    def sort_beans_for_index(group_key, beans)
      beans.sort_by do |bean|
        case group_key
        when "open"
          [
            descending_time_sort(bean[:latest_brew_at]),
            descending_time_sort(bean.opened_on),
            descending_time_sort(bean.created_at),
            bean.name.to_s.downcase
          ]
        when "stock"
          [
            descending_time_sort(bean.purchased_on),
            descending_time_sort(bean.roast_date),
            descending_time_sort(bean.created_at),
            bean.name.to_s.downcase
          ]
        when "finished"
          [
            descending_time_sort(bean.finished_at || bean[:latest_brew_at]),
            descending_time_sort(bean[:latest_brew_at]),
            descending_time_sort(bean.opened_on),
            bean.name.to_s.downcase
          ]
        else
          [
            descending_time_sort(bean.archived_at),
            descending_time_sort(bean.opened_on),
            bean.name.to_s.downcase
          ]
        end
      end
    end

    def descending_time_sort(value)
      return Float::INFINITY if value.blank?

      -value.to_time.to_i
    end
end
