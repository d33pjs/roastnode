class WorkspaceWasteStatistics
  LIMIT = 5

  def initialize(beans:, brews:, discarded_deltas:)
    @beans = beans
    @espresso_brews = brews.select(&:espresso?)
    @discarded_deltas = discarded_deltas
  end

  def call
    { leftovers:, grounds:, channeling:, discarded: }
  end

  private
    def discarded
      rows = @beans.filter_map do |bean|
        grams = -@discarded_deltas.fetch(bean.id, 0)
        next unless grams.positive?

        { bean:, grams:, estimated_cost_cents: price_for(bean, grams) }
      end
      priced_costs = rows.filter_map { |row| row[:estimated_cost_cents] }
      estimated_cost_cents = priced_costs.sum.round if priced_costs.any?
      {
        grams: rows.sum { |row| row[:grams] },
        estimated_cost_cents:,
        unpriced_grams: rows.select { |row| row[:estimated_cost_cents].nil? }.sum { |row| row[:grams] },
        rankings: rows.sort_by { |row| [ -row[:grams], row[:bean].display_name, row[:bean].id ] }.first(LIMIT)
      }
    end

    def price_for(bean, grams)
      return if bean.purchase_price_cents.nil? || !bean.bag_size_grams.to_d.positive?

      grams * bean.purchase_price_cents / bean.bag_size_grams
    end

    def leftovers
      @beans.select { |bean| bean.opened_on.present? && (bean.finished? || bean.archived?) && bean.remaining_grams.positive? }
        .map { |bean| { bean:, grams: bean.remaining_grams } }
        .sort_by { |row| [ -row[:grams], row[:bean].display_name, row[:bean].id ] }.first(LIMIT)
    end

    def grounds
      @espresso_brews.select { |brew| brew.ground_weight_grams.present? && brew.dose_grams.present? }
        .group_by(&:bean).filter_map do |bean, brews|
          grams = brews.sum { |brew| [ brew.ground_weight_grams - brew.dose_grams, 0.to_d ].max }
          { bean:, grams:, sample_count: brews.size } if grams.positive?
        end.sort_by { |row| [ -row[:grams], -row[:sample_count], row[:bean].display_name, row[:bean].id ] }.first(LIMIT)
    end

    def channeling
      @espresso_brews.reject { |brew| brew.channeling.nil? }.group_by(&:bean).filter_map do |bean, brews|
        count = brews.count(&:channeling?)
        { bean:, count:, sample_count: brews.size, percent: (count.to_d * 100 / brews.size).round } if count.positive?
      end.sort_by { |row| [ -row[:count], -row[:percent], -row[:sample_count], row[:bean].display_name, row[:bean].id ] }.first(LIMIT)
    end
end
