require "application_system_test_case"

class DashboardsTest < ApplicationSystemTestCase
  test "authenticated user visits the dashboard" do
    login_as users(:default_user)
    visit dashboard_url

    assert_selector "h1", text: "Dashboard"
  end

  test "guest is redirected to login when visiting the dashboard" do
    visit dashboard_url

    assert_current_path new_user_session_path
    assert_selector "input[name='user[email]']"
  end
end

