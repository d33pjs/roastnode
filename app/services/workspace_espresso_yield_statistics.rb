class WorkspaceEspressoYieldStatistics
  FIELDS = %i[dose_grams brew_temperature_celsius total_time_seconds].freeze

  def initialize(brews:, inputs:)
    @brews = brews
    @inputs = inputs
  end

  def call
    setup = inputs ? parsed_setup : suggested_setup
    groups = setup ? setups.fetch(setup, {}) : {}
    coffees = groups.values.map { |shots| summarize(shots) }
      .sort_by { |coffee| [ coffee[:deviation] || Float::INFINITY, -coffee[:shots].size, coffee[:bean].display_name, coffee[:bean].id ] }

    {
      inputs: inputs || FIELDS.zip(setup || []).to_h,
      invalid: inputs && setup.nil?,
      coffees:,
      axis: coffees.any? ? chart_axis(coffees) : []
    }
  end

  private
    attr_reader :brews, :inputs

    def setups
      @setups ||= brews.each_with_object({}) do |brew, result|
        setup = FIELDS.map { |field| brew.public_send(field) }
        next unless brew.beverage_grams&.positive? && setup.all? { |value| value&.positive? }

        groups = result[setup] ||= {}
        (groups[brew.bean.coffee_history_id] ||= []) << brew
      end
    end

    def suggested_setup
      setups.max_by do |setup, groups|
        sizes = groups.values.map(&:size)
        [ sizes.count { |size| size > 1 }, sizes.size, sizes.sum, *setup.map { |value| -value } ]
      end&.first
    end

    def parsed_setup
      seconds_input = inputs[:total_time_seconds].to_s.strip
      return unless seconds_input.match?(/\A\d+\z/) && seconds_input.to_i.positive?

      decimals = FIELDS.first(2).map do |field|
        normalized = LocalizedNumberParser.normalize_decimal(inputs[field]).to_s.strip
        BigDecimal(normalized) if normalized.match?(/\A\+?(?:\d+(?:\.\d{1,2})?|\.\d{1,2})\z/)
      end
      return unless decimals.all? { |value| value&.positive? }

      [ *decimals, seconds_input.to_i ]
    end

    def summarize(shots)
      ordered_shots = shots.sort_by { |brew| [ brew.occurred_at, brew.id ] }.reverse
      weights = shots.map(&:beverage_grams)
      average = weights.sum / weights.size
      minimum, maximum = weights.minmax
      gap = maximum - minimum if weights.many?
      {
        bean: ordered_shots.first.bean,
        shots: ordered_shots,
        minimum:,
        maximum:,
        average:,
        deviation: sample_deviation(weights, average),
        gap:,
        points: shots.map { |brew| [ brew.beverage_grams, brew.flow_control_used? ] }.tally
      }
    end

    def sample_deviation(weights, average)
      return if weights.one?

      sum_of_squares = weights.sum { |weight| (weight - average)**2 }
      Math.sqrt(sum_of_squares / (weights.size - 1)).round(2)
    end

    def chart_axis(coffees)
      lower = [ coffees.map { |coffee| coffee[:minimum] }.min.floor - 1, 0 ].max
      upper = coffees.map { |coffee| coffee[:maximum] }.max.ceil + 1
      step = (upper - lower).to_d / 4
      5.times.map { |index| lower + step * index }
    end
end
