require "test_helper"

class DashboardHelperTest < ActionView::TestCase
  test "formatted_display_date for today period shows specific date" do
    date = Date.new(2024, 6, 15)
    assert_equal "Jun 15, 2024", formatted_display_date("today", date, date)
  end

  test "formatted_display_date for week period shows date range" do
    start_date = Date.new(2024, 6, 10)
    end_date = Date.new(2024, 6, 16)
    assert_equal "Jun 10 – Jun 16", formatted_display_date("week", start_date, end_date)
  end

  test "formatted_display_date for month period shows month and year" do
    start_date = Date.new(2024, 6, 1)
    end_date = Date.new(2024, 6, 30)
    assert_equal "June 2024", formatted_display_date("month", start_date, end_date)
  end

  test "date_nav_link for today period navigates by one day" do
    date = Date.new(2024, 6, 15)
    prev_link = date_nav_link(:prev, "today", date)
    next_link = date_nav_link(:next, "today", date)

    assert_includes prev_link, "2024-06-14"
    assert_includes next_link, "2024-06-16"
  end

  test "date_nav_link for week period navigates by one week" do
    start_date = Date.new(2024, 6, 10)
    prev_link = date_nav_link(:prev, "week", start_date)
    next_link = date_nav_link(:next, "week", start_date)

    assert_includes prev_link, "2024-06-03"
    assert_includes next_link, "2024-06-17"
  end

  test "date_nav_link for month period navigates by one month" do
    start_date = Date.new(2024, 6, 1)
    prev_link = date_nav_link(:prev, "month", start_date)
    next_link = date_nav_link(:next, "month", start_date)

    assert_includes prev_link, "2024-05-01"
    assert_includes next_link, "2024-07-01"
  end
end
