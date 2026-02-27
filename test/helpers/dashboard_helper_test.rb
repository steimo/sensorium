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

  # date_nav_title_parts – current periods

  test "date_nav_title_parts returns Today's Balance for current day" do
    parts = date_nav_title_parts("today", Date.current)
    assert_equal({before: "", label: "Today's", after: "Balance"}, parts)
  end

  test "date_nav_title_parts returns This Week's Balance for current week" do
    parts = date_nav_title_parts("week", Date.current)
    assert_equal({before: "", label: "This Week's", after: "Balance"}, parts)
  end

  test "date_nav_title_parts returns This Month's Balance for current month" do
    parts = date_nav_title_parts("month", Date.current)
    assert_equal({before: "", label: "This Month's", after: "Balance"}, parts)
  end

  # date_nav_title_parts – non-current periods

  test "date_nav_title_parts returns Balance for with formatted date for past day" do
    date = Date.new(2024, 3, 15)
    parts = date_nav_title_parts("today", date)
    assert_equal "Balance for", parts[:before]
    assert_equal "Mar 15, 2024", parts[:label]
    assert_equal "", parts[:after]
  end

  test "date_nav_title_parts returns Balance for with date range for non-current week" do
    date = Date.new(2024, 3, 15)
    parts = date_nav_title_parts("week", date)
    assert_equal "Balance for", parts[:before]
    assert_equal date_nav_label("week", date), parts[:label]
    assert_equal "", parts[:after]
  end

  test "date_nav_title_parts returns Balance for with month year for non-current month" do
    date = Date.new(2024, 3, 15)
    parts = date_nav_title_parts("month", date)
    assert_equal "Balance for", parts[:before]
    assert_equal "March 2024", parts[:label]
    assert_equal "", parts[:after]
  end
end
