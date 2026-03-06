require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:default_user)
    login_as @user
  end

  test "responds successfully without a date param" do
    get dashboard_path
    assert_response :success
  end

  test "responds successfully with a valid date param" do
    get dashboard_path(date: "2024-05-15")
    assert_response :success
  end

  test "responds successfully with an invalid date param and defaults to today" do
    get dashboard_path(date: "not-a-date")
    assert_response :success
  end

  test "uses today when no date param given" do
    get dashboard_path
    assert_response :success
    # Header shows today's label
    assert_select "h1", text: /Today's balance/
  end

  test "shows selected date in header when a past date is given" do
    get dashboard_path(date: "2024-01-01")
    assert_response :success
    assert_select "h1", text: /Monday, Jan 1, 2024/
  end

  test "timeline returns JSON with expected keys" do
    get dashboard_timeline_path(year: 2024, date: "2024-05-15"), as: :json
    assert_response :success
    json = response.parsed_body
    assert_equal 2024, json["year"]
    assert_equal "2024-05-15", json["selected_date"]
    assert_match(/\d{4}-\d{2}-\d{2}/, json["today"])
    assert_kind_of Array, json["active_dates"]
    json["active_dates"].each { |d| assert_match(/\A\d{4}-\d{2}-\d{2}\z/, d) }
  end

  test "timeline defaults year to current year when not provided" do
    get dashboard_timeline_path, as: :json
    assert_response :success
    assert_equal Date.today.year, response.parsed_body["year"]
  end

  test "timeline active_dates are within the requested year" do
    get dashboard_timeline_path(year: 2024), as: :json
    assert_response :success
    json = response.parsed_body
    json["active_dates"].each { |d| assert_equal "2024", d.split("-").first }
  end
end
