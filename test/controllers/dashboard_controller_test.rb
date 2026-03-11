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
    assert_select "h1", text: /1 Jan 2024, Monday/
  end

  test "renders a turbo-frame placeholder for the timeline" do
    get dashboard_path
    assert_response :success
    assert_select "turbo-frame[id='timeline']"
  end

  test "shows empty state when user has no senses" do
    logout
    login_as users(:user_without_senses)
    get dashboard_path
    assert_response :success
    assert_select "div", text: /No senses added yet/
    assert_select "a[href='#{settings_senses_path}']", text: /Add one in Settings/
    assert_select "turbo-frame[id='timeline']"
  end
end
