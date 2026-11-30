class HomepageSummary
  def initialize(workspace:, now:)
    @workspace = workspace
    @now = now
  end

  def call
    { brews: brew_counts, bags: bag_counts }
  end

  private
    def brew_counts
      brews = @workspace.brews

      {
        last_24h: brews.where(occurred_at: (@now - 24.hours)..@now).count,
        this_week: brews.where(occurred_at: @now.beginning_of_week(:monday)..@now).count,
        this_month: brews.where(occurred_at: @now.beginning_of_month..@now).count,
        all_time: brews.count
      }
    end

    def bag_counts
      bags = @workspace.beans.open.reorder(nil).select(:id, :remaining_grams).to_a
      estimates = BeanBrewEstimate.for_bags(workspace: @workspace, beans: bags)

      {
        open: bags.size,
        nearly_finished: estimates.values.count { |estimate| estimate && (0..4).cover?(estimate) }
      }
    end
end
