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

  test "date_nav_title_parts returns Today's for current day" do
    assert_equal({before: "", label: "Today's", after: "Balance"}, date_nav_title_parts("today", Date.current))
  end

  test "date_nav_title_parts returns This Week's for current week" do
    assert_equal({before: "", label: "This Week's", after: "Balance"}, date_nav_title_parts("week", Date.current))
  end

  test "date_nav_title_parts returns This Month's for current month" do
    assert_equal({before: "", label: "This Month's", after: "Balance"}, date_nav_title_parts("month", Date.current))
  end

  # date_nav_title_parts – non-current periods

  test "date_nav_title_parts returns Balance for with date for past day" do
    date = Date.new(2024, 3, 15)
    assert_equal({before: "Balance for", label: "Mar 15, 2024", after: ""}, date_nav_title_parts("today", date))
  end

  test "date_nav_title_parts returns Balance for with range for non-current week" do
    date = Date.new(2024, 3, 15)
    assert_equal({before: "Balance for", label: date_nav_label("week", date), after: ""}, date_nav_title_parts("week", date))
  end

  test "date_nav_title_parts returns Balance for with month year for non-current month" do
    date = Date.new(2024, 3, 15)
    assert_equal({before: "Balance for", label: "March 2024", after: ""}, date_nav_title_parts("month", date))
  end
end
