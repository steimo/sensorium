require "test_helper"

class DashboardHelperTest < ActionView::TestCase
  # date_nav_label

  test "date_nav_label for today period formats as US-style month day year" do
    date = Date.new(2024, 3, 15)
    assert_equal "Mar 15, 2024", date_nav_label("today", date)
  end

  test "date_nav_label for week period formats as range" do
    date = Date.new(2024, 3, 15)
    start_of_week = date.beginning_of_week
    end_of_week   = date.end_of_week
    expected = "#{start_of_week.strftime("%b %-d")} – #{end_of_week.strftime("%b %-d, %Y")}"
    assert_equal expected, date_nav_label("week", date)
  end

  test "date_nav_label for month period formats as month and year" do
    date = Date.new(2024, 3, 15)
    assert_equal "March 2024", date_nav_label("month", date)
  end

  test "date_nav_label defaults to day format for unknown period" do
    date = Date.new(2024, 3, 15)
    assert_equal "Mar 15, 2024", date_nav_label("unknown", date)
  end

  # date_nav_title – current periods

  test "date_nav_title returns Today's Balance for current day" do
    assert_equal "Today's Balance", date_nav_title("today", Date.current)
  end

  test "date_nav_title returns This Week's Balance for current week" do
    assert_equal "This Week's Balance", date_nav_title("week", Date.current)
  end

  test "date_nav_title returns This Month's Balance for current month" do
    assert_equal "This Month's Balance", date_nav_title("month", Date.current)
  end

  # date_nav_title – non-current periods

  test "date_nav_title returns Balance with date for past day" do
    date = Date.new(2024, 3, 15)
    assert_equal "Balance for Mar 15, 2024", date_nav_title("today", date)
  end

  test "date_nav_title returns Balance with range for non-current week" do
    date = Date.new(2024, 3, 15)
    assert_equal "Balance for #{date_nav_label("week", date)}", date_nav_title("week", date)
  end

  test "date_nav_title returns Balance with month year for non-current month" do
    date = Date.new(2024, 3, 15)
    assert_equal "Balance for March 2024", date_nav_title("month", date)
  end
end
