require "test_helper"

class EspressoYieldStatisticsControllerTest < ActionDispatch::IntegrationTest
  test "readers compare measured espresso yield across linked bags at the same setup" do
    memberships(:owner).update!(role: "viewer")
    bean = beans(:open_household)
    linked_bag = beans(:archived_household)
    linked_bag.update!(coffee_history: bean.coffee_history)
    record_yield(bean, beverage_grams: 36, flow_control_used: true)
    record_yield(linked_bag, beverage_grams: 38, bean_weight_grams: 19, flow_control_used: false)
    record_yield(beans(:second_open_household), beverage_grams: 30)
    record_yield(beans(:second_open_household), beverage_grams: 42)
    record_yield(beans(:archived_household), beverage_grams: 99, brew_temperature_celsius: 92.26)
    record_yield(bean, beverage_grams: 98, dose_grams: 18.26)
    record_yield(bean, beverage_grams: 97, dose_grams: nil)
    brews(:other_workspace_brew).update!(dose_grams: 18.25, brew_temperature_celsius: 92.25, total_time_seconds: 25)

    sign_in_as(users(:one))
    get statistics_path, params: { yield_setup: { dose_grams: "18,25", brew_temperature_celsius: "92,25", total_time_seconds: "25" } }

    assert_response :success
    assert_select "[data-testid=statistics-espresso-yield]" do
      rows = css_select("[data-testid=yield-coffee]")
      assert_equal 2, rows.size
      assert_match(/House Blend|Finished Bag/, rows.first.text)
      assert_match(/Morning Lot/, rows.last.text)
      assert_select "[data-testid=yield-sample-count]", text: "2 shots", count: 2
      assert_select "[data-testid=yield-deviation]", text: /1[.,]41g/
      assert_select "[data-testid=yield-deviation]", text: /8[.,]49g/
      assert_select "[data-testid=yield-comparison-chart] [data-testid=yield-plot-row]", count: 2
      assert_select "[data-testid=yield-gap]", text: "2g gap"
      assert_select "[data-testid=yield-gap]", text: "12g gap"
      assert_select "[data-testid=yield-flow-control-marker]", count: 1
      assert_select "[data-testid=yield-shot-flow-control]", text: "Used", count: 1
      assert_select "[data-testid=yield-shot-flow-control]", text: "Not used", count: 1
      assert_select "[data-testid=yield-shot-flow-control]", text: "Unrecorded", count: 2
    end
    assert_not_includes response.body, "Other Workspace Bean"
    [ 97, 98, 99 ].each do |grams|
      assert_not_includes css_select("[data-testid=statistics-espresso-yield]").first.text, "#{grams}g"
    end
  end

  test "old Bean In links use the suggested dose instead of reinterpreting the bean weight" do
    record_yield(beans(:open_household), beverage_grams: 36, dose_grams: 17.5)
    sign_in_as(users(:one))

    get statistics_path, params: { yield_setup: { bean_weight_grams: "18.25", brew_temperature_celsius: "90", total_time_seconds: "30" } }

    assert_response :success
    assert_select "[data-testid=statistics-espresso-yield] input[name='yield_setup[dose_grams]']" do |inputs|
      assert_match(/17[.,]5/, inputs.first["value"])
    end
    assert_select "[data-testid=yield-shot-grams]", "36g"
  end

  test "suggested setup favors repeat comparisons and an explicit setup survives wider filters" do
    2.times do
      record_yield(beans(:open_household), beverage_grams: 35)
      record_yield(beans(:second_open_household), beverage_grams: 40)
    end
    5.times { record_yield(beans(:open_household), beverage_grams: 38, total_time_seconds: 30) }

    sign_in_as(users(:one))
    get statistics_path

    assert_response :success
    assert_select "[data-testid=statistics-espresso-yield] input[name='yield_setup[dose_grams]']"
    assert_select "[data-testid=statistics-espresso-yield] input[name='yield_setup[total_time_seconds]'][value='25']"
    assert_select "[data-testid=yield-coffee]", count: 2
    assert_select "[data-testid=yield-marker][title=?]", "35g · 2 shots", count: 1

    setup = { dose_grams: "18.25", brew_temperature_celsius: "92.25", total_time_seconds: "30" }
    get statistics_path, params: { yield_setup: setup }

    assert_response :success
    assert_select "[data-testid=statistics-timeframe-last_30_days][href=?]", statistics_path(timeframe: "last_30_days", yield_setup: setup)
    assert_select "[data-testid=statistics-filter-panel] input[name='yield_setup[total_time_seconds]'][value='30']"
    assert_select "[data-testid=yield-sample-count]", "5 shots"
  end

  test "comparison filters include the active dates, logger and recipient" do
    bean = beans(:open_household)
    record_yield(bean, beverage_grams: 34, recipient_kind: "guest")
    record_yield(bean, beverage_grams: 39, recipient_kind: "guest", occurred_at: 14.days.ago)
    record_yield(bean, beverage_grams: 44, recipient_kind: "guest", user: users(:two))
    record_yield(beans(:second_open_household), beverage_grams: 49)

    sign_in_as(users(:one))
    get statistics_path, params: { timeframe: "last_7_days", logger_id: users(:one).id, recipient: "guests" }

    assert_response :success
    assert_select "[data-testid=statistics-espresso-yield]" do
      assert_select "[data-testid=yield-coffee]", count: 1
      assert_select "[data-testid=yield-sample-count]", "1 shot"
      assert_select "[data-testid=yield-deviation]", "Needs another shot"
      assert_select "[data-testid=yield-gap]", count: 0
      assert_select "[data-testid=yield-shot-grams]", "34g"
    end
  end

  test "comparison prompts for a complete valid setup" do
    sign_in_as(users(:one))
    get statistics_path, params: { yield_setup: { dose_grams: [], brew_temperature_celsius: "92", total_time_seconds: "25.5" } }

    assert_response :success
    assert_select "[data-testid=yield-invalid-setup]"
    assert_select "[data-testid=yield-coffee]", count: 0
  end

  test "comparison requires authentication" do
    get statistics_path

    assert_redirected_to new_session_path
  end

  private
    def record_yield(bean, **attributes)
      workspaces(:household).brews.create!(
        {
          bean:, user: users(:one), bean_weight_grams: 18.25, dose_grams: 18.25,
          brew_temperature_celsius: 92.25, total_time_seconds: 25
        }.merge(attributes)
      )
    end
end
