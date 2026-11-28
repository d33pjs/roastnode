require "test_helper"

class WasteStatisticsControllerTest < ActionDispatch::IntegrationTest
  test "private statistics render all rankings and explain different filter scopes" do
    sign_in_as(users(:one))
    source = beans(:open_household)
    source.update!(remaining_grams: 14, finished_at: Time.current)
    brews(:morning_espresso).update!(ground_weight_grams: 20, dose_grams: 18, channeling: true)
    get statistics_path
    assert_response :success
    %w[leftovers grounds channeling].each do |kind|
      assert_select "[data-testid=statistics-waste-#{kind}] a[href=?]", bean_path(source)
    end
    assert_select "[data-testid=statistics-waste-leftovers]", text: /All-time/
    assert_select "[data-testid=statistics-waste-grounds]", text: /Measured ground coffee/
    assert_select "body", text: /Translation missing/, count: 0
    assert_select "a[href=?]", bean_path(beans(:other_workspace_open)), count: 0
  end

  test "all time includes discarded inventory before the first brew" do
    sign_in_as(users(:one))
    source = beans(:open_household)
    source.inventory_adjustments.create!(workspace: source.workspace, user: users(:one), reason: "discard", delta_grams: -25, occurred_at: 14.days.ago)
    unpriced = beans(:second_open_household)
    unpriced.inventory_adjustments.create!(workspace: source.workspace, user: users(:one), reason: "discard", delta_grams: -20, occurred_at: 14.days.ago)

    get statistics_path(timeframe: "all_time")

    assert_response :success
    assert_select "[data-testid=statistics-waste-discarded]" do
      assert_select "a[href=?]", bean_path(source)
      assert_select "a[href=?]", bean_path(unpriced)
      assert_select "[data-testid=statistics-discarded-weight]", text: "45g"
      assert_select "[data-testid=statistics-discarded-cost]", text: /1[.,]29 EUR/
      assert_select "p", text: /Price missing for 20g/
    end

    get statistics_path(timeframe: "last_7_days")
    assert_select "[data-testid=statistics-waste-discarded] a", count: 0
  end

  test "discarded weight retains hundredths of a gram" do
    sign_in_as(users(:one))
    source = beans(:second_open_household)
    source.update!(remaining_grams: 0.01)

    get finish_bean_path(source)
    assert_select "[data-testid=bean-finish-remaining]", text: /0[.,]01g/

    BeanLeftoverDiscard.call(source:, user: users(:one))
    get statistics_path
    assert_select "[data-testid=statistics-discarded-weight]", text: /\A0[.,]01g\z/
    assert_select "[data-testid=statistics-waste-discarded] li", text: /0[.,]01g/
  end
end
