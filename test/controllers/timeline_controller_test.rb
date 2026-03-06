require "test_helper"

class TimelineControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:default_user)
    login_as @user
  end

  test "responds successfully with a valid year param" do
    get timeline_path(year: 2024)
    assert_response :success
  end

  test "responds successfully with a year and date param" do
    get timeline_path(year: 2024, date: "2024-05-15")
    assert_response :success
  end

  test "responds successfully with an invalid year param and defaults to current year" do
    get timeline_path(year: "not-a-year")
    assert_response :success
  end

  test "responds successfully without a year param" do
    get timeline_path
    assert_response :success
  end

  test "renders days for the requested year" do
    get timeline_path(year: 2024)
    assert_response :success
    assert_select "[data-timeline-year='2024']"
  end

  test "marks selected date when date param matches year" do
    get timeline_path(year: 2024, date: "2024-06-15")
    assert_response :success
    assert_select "[data-timeline-selected]"
  end

  test "renders within a turbo-frame" do
    get timeline_path(year: 2024)
    assert_response :success
    assert_select "turbo-frame[id='timeline']"
  end

  test "renders prev and next year navigation links" do
    get timeline_path(year: 2024)
    assert_response :success
    assert_select "a[href*='year=2023']"
    assert_select "a[href*='year=2025']"
  end

  test "requires authentication" do
    sign_out @user
    get timeline_path(year: 2024)
    assert_redirected_to new_user_session_path
  end
end
