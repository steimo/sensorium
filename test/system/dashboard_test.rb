require "application_system_test_case"

class DashboardsTest < ApplicationSystemTestCase
  test "authenticated user visits the dashboard" do
    login_as users(:default_user)
    visit dashboard_url

    assert_selector "h1", text: "Sensorium"
  end

  test "guest is redirected to login when visiting the dashboard" do
    visit dashboard_url

    assert_current_path new_user_session_path
    assert_selector "input[name='user[email]']"
  end

  test "user can access inline activity form via Quick Add" do
    login_as users(:default_user)
    visit dashboard_url

    # Click Quick Add button (there should be at least one sense card)
    click_link "+ Quick Add", match: :first

    # Should show the inline form
    assert_selector "select[name='activity[extension_id]']"
    assert_selector "input[name='activity[duration]']"
    assert_selector "input[name='activity[occurred_on]']"
  end
end
