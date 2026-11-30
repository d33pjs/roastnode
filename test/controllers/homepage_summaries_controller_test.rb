require "test_helper"

class HomepageSummariesControllerTest < ActionDispatch::IntegrationTest
  SUMMARY_PATH = "/api/v1/homepage/summary"

  test "requires a valid bearer credential even with a browser session" do
    sign_in_as users(:one)
    token = issue_token

    [ nil, "Basic #{token}", "Bearer #{'a' * 64}", "Bearer #{token}, extra" ].each do |authorization|
      get SUMMARY_PATH, headers: { "Authorization" => authorization }.compact

      assert_response :unauthorized
      assert_equal({ "error" => "unauthorized" }, response.parsed_body)
      assert_equal "Bearer", response.headers["WWW-Authenticate"]
      assert_equal "no-store", response.headers["Cache-Control"]
    end

    get SUMMARY_PATH, params: { token: token }
    assert_response :unauthorized
  end

  test "uses the credential workspace and rejects query parameters" do
    sign_in_as users(:two)
    token = issue_token

    get SUMMARY_PATH, headers: bearer(token)

    assert_response :success
    assert_equal "application/json", response.media_type
    assert_equal "no-store", response.headers["Cache-Control"]
    assert_equal 2, response.parsed_body.dig("bags", "open")
    assert_equal 1, response.parsed_body.dig("brews", "all_time")

    get SUMMARY_PATH, params: { workspace_id: workspaces(:other_household).id }, headers: bearer(token)

    assert_response :bad_request
    assert_equal({ "error" => "unexpected_query_parameters" }, response.parsed_body)
  end

  test "counts rolling and calendar brews using the credential timezone" do
    now = Time.find_zone!("Europe/Berlin").local(2026, 9, 1, 0, 30)
    brew = brews(:morning_espresso)
    brew.update!(occurred_at: now - 24.hours)
    [ now - 24.hours - 1.second, now.beginning_of_month - 1.second, now.beginning_of_month,
      now.beginning_of_week(:monday) - 1.second, now.beginning_of_week(:monday) ].each do |occurred_at|
      brew.dup.update!(occurred_at:)
    end
    brew.bean.reload.update!(remaining_grams: 150)
    brews(:other_workspace_brew).update!(occurred_at: now)

    travel_to now do
      get SUMMARY_PATH, headers: bearer(issue_token)
    end

    assert_response :success
    assert_equal({
      "brews" => { "last_24h" => 3, "this_week" => 5, "this_month" => 1, "all_time" => 6 },
      "bags" => { "open" => 2, "nearly_finished" => 0 }
    }, response.parsed_body)
  end

  test "counts the previous 24 elapsed hours across daylight saving changes" do
    now = Time.find_zone!("Europe/Berlin").local(2026, 3, 29, 13)
    brew = brews(:morning_espresso)
    brew.update!(occurred_at: now - 24.hours)
    brew.dup.update!(occurred_at: now - 24.hours - 1.second)

    travel_to now do
      get SUMMARY_PATH, headers: bearer(issue_token)
    end

    assert_response :success
    assert_equal 1, response.parsed_body.dig("brews", "last_24h")
  end

  test "counts estimates of zero through four only for open workspace bags with brew history" do
    brew = brews(:morning_espresso)
    brew.dup.update!(bean_weight_grams: 14, dose_grams: 10)
    brew.update!(dose_grams: 10)
    brew.bean.reload.update!(remaining_grams: 79)
    [ [ 1, {} ], [ 90, {} ], [ 1, { opened_on: nil } ], [ 1, { finished_at: Time.current } ],
      [ 1, { archived_at: Time.current } ], [ 0, {} ] ].each do |remaining, attributes|
      bean = brew.bean.dup
      bean.update!(attributes)
      brew.dup.update!(bean:)
      bean.reload.update!(remaining_grams: remaining)
    end
    beans(:second_open_household).update!(remaining_grams: 1)
    beans(:other_workspace_open).update!(remaining_grams: 1)

    get SUMMARY_PATH, headers: bearer(issue_token)

    assert_response :success
    assert_equal({ "open" => 4, "nearly_finished" => 2 }, response.parsed_body.fetch("bags"))
  end

  test "returns integer zeros for an empty household and rejects a revoked token" do
    workspace = Workspace.create!(name: "Empty", kind: :household, default_currency: "EUR")
    token = issue_token(workspace:)

    get SUMMARY_PATH, headers: bearer(token)
    assert_response :success
    assert_equal({
      "brews" => { "last_24h" => 0, "this_week" => 0, "this_month" => 0, "all_time" => 0 },
      "bags" => { "open" => 0, "nearly_finished" => 0 }
    }, response.parsed_body)

    workspace.homepage_tokens.find_by!(name: "Living room").destroy!

    get SUMMARY_PATH, headers: bearer(token)
    assert_response :unauthorized
  end

  test "rejects credentials if their workspace is no longer a household" do
    workspace = workspaces(:household)
    token = issue_token(workspace:)
    workspace.update!(kind: :roaster)

    get SUMMARY_PATH, headers: bearer(token)

    assert_response :unauthorized
  end

  private
    def issue_token(workspace: workspaces(:household))
      HomepageToken.issue!(workspace:, name: "Living room", time_zone: "Europe/Berlin")
    end

    def bearer(token)
      { "Authorization" => "Bearer #{token}" }
    end
end
