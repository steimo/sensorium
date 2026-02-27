require "test_helper"

class DashboardHelperTest < ActionView::TestCase
  test "balance_title returns Today's Balance when date is today in today view" do
    assert_equal "Today's Balance", balance_title("today", Date.today)
  end

  test "balance_title returns formatted date when date is not today in today view" do
    date = Date.new(2025, 3, 15)
    assert_equal "Balance for Mar 15, 2025", balance_title("today", date)
  end

  test "balance_title returns This Week's Balance for current week" do
    assert_equal "This Week's Balance", balance_title("week", Date.today)
  end

  test "balance_title returns formatted week range for non-current week" do
    date = Date.new(2025, 3, 15) # week of Mar 10–16, 2025
    title = balance_title("week", date)
    assert_match(/Balance for/, title)
    assert_match(/Mar/, title)
  end

  test "balance_title returns This Month's Balance for current month" do
    assert_equal "This Month's Balance", balance_title("month", Date.today)
  end

  test "balance_title returns formatted month for non-current month" do
    date = Date.new(2025, 3, 15)
    assert_equal "Balance for March 2025", balance_title("month", date)
  end

  test "format_week_range for same month" do
    start_date = Date.new(2026, 2, 23)
    end_date = Date.new(2026, 3, 1)
    result = format_week_range(start_date, end_date)
    assert_equal "Feb 23 – Mar 1, 2026", result
  end

  test "format_week_range for different years" do
    start_date = Date.new(2025, 12, 29)
    end_date = Date.new(2026, 1, 4)
    result = format_week_range(start_date, end_date)
    assert_equal "Dec 29, 2025 – Jan 4, 2026", result
  end
end
