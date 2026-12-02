class StatisticsController < ApplicationController
  DEFAULT_TIMEFRAME = "last_7_days"
  TIMEFRAMES = %w[
    last_7_days
    last_30_days
    last_90_days
    this_year
    all_time
  ].freeze

  def index
    @statistics_timeframe = statistics_timeframe
    @statistics_timeframe_options = TIMEFRAMES
    @statistics_start_date, @statistics_end_date = statistics_date_range

    people = WorkspaceStatisticsPeople.new(workspace: current_workspace)
    @statistics_logger_users = people.logger_users
    @statistics_recipient_users = people.recipient_users
    @statistics_logger_id = people.resolve_logger_id(params[:logger_id])
    @statistics_recipient_filter = people.resolve_recipient_filter(params[:recipient])
    @statistics_yield_inputs = statistics_yield_inputs

    @statistics = WorkspaceStatistics.new(
      workspace: current_workspace,
      start_date: @statistics_start_date,
      end_date: @statistics_end_date,
      logger_id: @statistics_logger_id,
      recipient_filter: @statistics_recipient_filter,
      yield_inputs: @statistics_yield_inputs
    ).call
  end

  helper_method :statistics_people_params, :statistics_time_params, :statistics_yield_params

  private
    def statistics_yield_inputs
      return unless params.key?(:yield_setup)

      setup = params[:yield_setup]
      return if setup.is_a?(ActionController::Parameters) && setup.key?(:bean_weight_grams) && !setup.key?(:dose_grams)

      WorkspaceEspressoYieldStatistics::FIELDS.index_with do |field|
        value = setup[field] if setup.is_a?(ActionController::Parameters)
        value.is_a?(String) ? value.first(24) : ""
      end
    end

    def statistics_yield_params
      @statistics_yield_inputs ? { yield_setup: @statistics_yield_inputs } : {}
    end

    def statistics_people_params
      {
        logger_id: @statistics_logger_id,
        recipient: @statistics_recipient_filter
      }.compact
    end

    def statistics_time_params
      if @statistics_timeframe.present?
        { timeframe: @statistics_timeframe }
      else
        {
          start_date: @statistics_start_date.iso8601,
          end_date: @statistics_end_date.iso8601
        }
      end
    end

    def statistics_timeframe
      params[:timeframe].presence_in(TIMEFRAMES) || (manual_date_filter? ? nil : DEFAULT_TIMEFRAME)
    end

    def manual_date_filter?
      params[:start_date].present? || params[:end_date].present?
    end

    def statistics_date_range
      return timeframe_date_range(@statistics_timeframe) if @statistics_timeframe.present?

      start_date = parse_statistics_date(params[:start_date]) || WorkspaceStatistics.default_start_date
      end_date = parse_statistics_date(params[:end_date]) || WorkspaceStatistics.default_end_date

      start_date > end_date ? [ end_date, start_date ] : [ start_date, end_date ]
    end

    def timeframe_date_range(timeframe)
      case timeframe
      when "last_7_days" then trailing_days_range(7)
      when "last_30_days" then trailing_days_range(30)
      when "last_90_days" then trailing_days_range(90)
      when "this_year" then [ Date.current.beginning_of_year, Date.current ]
      when "all_time" then all_time_date_range
      end
    end

    def trailing_days_range(days)
      [ Date.current - (days - 1), Date.current ]
    end

    def all_time_date_range
      scopes = [ current_workspace.brews, current_workspace.inventory_adjustments.discard ]
      first_date = scopes.filter_map { |scope| scope.minimum(:occurred_at)&.to_date }.min || Date.current
      last_date = scopes.filter_map { |scope| scope.maximum(:occurred_at)&.to_date }.push(Date.current).max
      [ first_date, last_date ]
    end

    def parse_statistics_date(value)
      return nil if value.blank?

      Date.iso8601(value)
    rescue ArgumentError
      nil
    end
end
