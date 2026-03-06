require "test_helper"

class TimelineServiceTest < ActiveSupport::TestCase
  def setup
    @user = users(:default_user)
  end

  test "returns activity_dates as an array" do
    service = TimelineService.new(@user, year: Date.today.year)
    assert_kind_of Array, service.activity_dates
  end

  test "returns only dates within the requested year" do
    year = 2024
    service = TimelineService.new(@user, year: year)
    service.activity_dates.each do |date|
      assert_equal year, date.year
    end
  end

  test "returns unique dates" do
    service = TimelineService.new(@user, year: Date.today.year)
    dates = service.activity_dates
    assert_equal dates.uniq.size, dates.size
  end

  test "accepts year as integer" do
    service = TimelineService.new(@user, year: 2023)
    assert_equal 2023, service.year
  end

  test "accepts year as string and converts to integer" do
    service = TimelineService.new(@user, year: "2023")
    assert_equal 2023, service.year
  end
end
