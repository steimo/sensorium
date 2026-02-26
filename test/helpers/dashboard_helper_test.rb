require "test_helper"

class DashboardHelperTest < ActionView::TestCase
  include DashboardHelper
  include ApplicationHelper
  include Rails.application.routes.url_helpers

  setup do
    Rails.application.routes.default_url_options[:host] = "example.com"
  end

  test "prev_period_date returns previous day for today period" do
    date = Date.new(2024, 6, 15)
    assert_equal Date.new(2024, 6, 14), prev_period_date(date, "today")
  end

  test "prev_period_date returns same day minus 7 for week period" do
    date = Date.new(2024, 6, 15)
    assert_equal Date.new(2024, 6, 8), prev_period_date(date, "week")
  end

  test "prev_period_date returns previous month for month period" do
    date = Date.new(2024, 6, 15)
    assert_equal Date.new(2024, 5, 15), prev_period_date(date, "month")
  end

  test "next_period_date returns next day for today period" do
    date = Date.new(2024, 6, 15)
    assert_equal Date.new(2024, 6, 16), next_period_date(date, "today")
  end

  test "next_period_date returns same day plus 7 for week period" do
    date = Date.new(2024, 6, 15)
    assert_equal Date.new(2024, 6, 22), next_period_date(date, "week")
  end

  test "next_period_date returns next month for month period" do
    date = Date.new(2024, 6, 15)
    assert_equal Date.new(2024, 7, 15), next_period_date(date, "month")
  end

  test "period_date_label formats today period as abbreviated date" do
    date = Date.new(2024, 6, 15)
    label = period_date_label(date, "today", date, date)
    assert_equal "Jun 15, 2024", label
  end

  test "period_date_label formats week period within same month" do
    date = Date.new(2024, 6, 15)
    start_date = Date.new(2024, 6, 10)
    end_date = Date.new(2024, 6, 16)
    label = period_date_label(date, "week", start_date, end_date)
    assert_equal "Jun 10 \u2013 16", label
  end

  test "period_date_label formats week period spanning two months" do
    date = Date.new(2024, 6, 29)
    start_date = Date.new(2024, 6, 24)
    end_date = Date.new(2024, 7, 7)
    label = period_date_label(date, "week", start_date, end_date)
    assert_equal "Jun 24 \u2013 Jul 7", label
  end

  test "period_date_label formats month period as month and year" do
    date = Date.new(2024, 6, 15)
    start_date = Date.new(2024, 6, 1)
    end_date = Date.new(2024, 6, 30)
    label = period_date_label(date, "month", start_date, end_date)
    assert_equal "June 2024", label
  end
end
