require "test_helper"

TURBO_FRAME_HEADERS = { "Turbo-Frame" => "timeline" }.freeze

class TimelineControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:default_user)
    login_as @user
  end

  # Direct (non-Turbo-Frame) requests must redirect to the dashboard

  test "redirects to dashboard when accessed directly without turbo frame" do
    get timeline_path(year: 2024)
    assert_redirected_to dashboard_path
  end

  test "redirects to dashboard with a year and date param when not a turbo frame request" do
    get timeline_path(year: 2024, date: "2024-05-15")
    assert_redirected_to dashboard_path
  end

  test "redirects to dashboard with an invalid year param when not a turbo frame request" do
    get timeline_path(year: "not-a-year")
    assert_redirected_to dashboard_path
  end

  test "redirects to dashboard without a year param when not a turbo frame request" do
    get timeline_path
    assert_redirected_to dashboard_path
  end

  # Turbo Frame requests must succeed and render the frame content

  test "responds successfully via turbo frame with a valid year param" do
    get timeline_path(year: 2024), headers: TURBO_FRAME_HEADERS
    assert_response :success
  end

  test "responds successfully via turbo frame with a year and date param" do
    get timeline_path(year: 2024, date: "2024-05-15"), headers: TURBO_FRAME_HEADERS
    assert_response :success
  end

  test "responds successfully via turbo frame with an invalid year param and defaults to current year" do
    get timeline_path(year: "not-a-year"), headers: TURBO_FRAME_HEADERS
    assert_response :success
  end

  test "responds successfully via turbo frame without a year param" do
    get timeline_path, headers: TURBO_FRAME_HEADERS
    assert_response :success
  end

  test "renders days for the requested year via turbo frame" do
    get timeline_path(year: 2024), headers: TURBO_FRAME_HEADERS
    assert_response :success
    assert_select "[data-timeline-year='2024']"
  end

  test "marks selected date when date param matches year via turbo frame" do
    get timeline_path(year: 2024, date: "2024-06-15"), headers: TURBO_FRAME_HEADERS
    assert_response :success
    assert_select "[data-timeline-selected]"
  end

  test "renders within a turbo-frame" do
    get timeline_path(year: 2024), headers: TURBO_FRAME_HEADERS
    assert_response :success
    assert_select "turbo-frame[id='timeline']"
  end

  test "renders prev and next year navigation links via turbo frame" do
    get timeline_path(year: 2024), headers: TURBO_FRAME_HEADERS
    assert_response :success
    assert_select "a[href*='year=2023']"
    assert_select "a[href*='year=2025']"
  end

  test "requires authentication" do
    sign_out @user
    get timeline_path(year: 2024), headers: TURBO_FRAME_HEADERS
    assert_redirected_to new_user_session_path
  end
end
