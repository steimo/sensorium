require "test_helper"

class DashboardHelperTest < ActionView::TestCase
  include ApplicationHelper

  # period_link

  test "period_link is active when params date matches the target date" do
    params[:date] = Date.today.to_s
    link = period_link("Today", Date.today)
    assert_includes link, "underline"
  end

  test "period_link is inactive when params date does not match the target date" do
    params[:date] = Date.today.to_s
    link = period_link("Week", Date.today.beginning_of_week - 7)
    assert_not_includes link, "underline"
  end

  test "period_link is active for today when no date param is present" do
    params.delete(:date)
    link = period_link("Today", Date.today)
    assert_includes link, "underline"
  end

  test "period_link links to date param with target date" do
    link = period_link("Week", Date.today.beginning_of_week)
    assert_includes link, "date=#{Date.today.beginning_of_week}"
  end

  # date_nav_title_parts – current date

  test "date_nav_title_parts returns Today's Balance for today" do
    assert_equal({before: "", label: "Today's", after: "Balance"}, date_nav_title_parts(Date.current))
  end

  # date_nav_title_parts – past dates

  test "date_nav_title_parts returns Balance for with date for a past day" do
    date = Date.new(2024, 3, 15)
    assert_equal({before: "Balance for", label: "Mar 15, 2024", after: ""}, date_nav_title_parts(date))
  end

  test "date_nav_title_parts formats the date label as abbreviated month day year" do
    assert_equal({before: "Balance for", label: "Jan 1, 2023", after: ""}, date_nav_title_parts(Date.new(2023, 1, 1)))
  end
end
