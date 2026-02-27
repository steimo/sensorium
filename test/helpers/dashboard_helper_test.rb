require "test_helper"

class DashboardHelperTest < ActionView::TestCase
  test "date_nav_label for today period formats as day month year" do
    date = Date.new(2024, 3, 15)
    assert_equal "15 Mar 2024", date_nav_label("today", date)
  end

  test "date_nav_label for week period formats as range" do
    date = Date.new(2024, 3, 15)
    start_of_week = date.beginning_of_week
    end_of_week   = date.end_of_week
    expected = "#{start_of_week.strftime("%-d %b")} – #{end_of_week.strftime("%-d %b %Y")}"
    assert_equal expected, date_nav_label("week", date)
  end

  test "date_nav_label for month period formats as month and year" do
    date = Date.new(2024, 3, 15)
    assert_equal "March 2024", date_nav_label("month", date)
  end

  test "date_nav_label defaults to day format for unknown period" do
    date = Date.new(2024, 3, 15)
    assert_equal "15 Mar 2024", date_nav_label("unknown", date)
  end
end
