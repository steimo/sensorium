require "test_helper"

class DashboardPresenterTest < ActiveSupport::TestCase
  def setup
    @user = users(:default_user)
    service = DashboardService.new(@user)

    @presenter = DashboardPresenter.new(
      senses: service.senses,
      impact_ratios: service.impact_ratios,
      activities: service.activities,
      extensions: service.extensions,
      period: service.period,
      start_date: service.start_date,
      end_date: service.end_date
    )
  end

  test "calculates grid classes for different sense counts" do
    senses = [ OpenStruct.new(id: 1) ]
    presenter = DashboardPresenter.new(
      senses: senses,
      impact_ratios: {},
      activities: [],
      extensions: [],
      period: "today",
      start_date: Date.today,
      end_date: Date.today
    )
    assert_equal "grid-cols-1", presenter.grid_classes

    senses = [ OpenStruct.new(id: 1), OpenStruct.new(id: 2), OpenStruct.new(id: 3) ]
    presenter = DashboardPresenter.new(
      senses: senses,
      impact_ratios: {},
      activities: [],
      extensions: [],
      period: "today",
      start_date: Date.today,
      end_date: Date.today
    )
    assert_equal "grid-cols-1 md:grid-cols-3", presenter.grid_classes
  end

  test "returns sense cards" do
    cards = @presenter.sense_cards
    assert_kind_of Array, cards
    cards.each do |card|
      assert_kind_of SenseCardPresenter, card
    end
  end

  test "returns recent activities sorted and limited" do
    recent = @presenter.recent_activities
    assert_kind_of Array, recent
    assert recent.size <= 5
  end

  test "recent_activities orders by occurred_on then id descending for consistent tiebreaking" do
    today = Date.today
    activities = [
      OpenStruct.new(occurred_on: today, id: 1, duration: 30),
      OpenStruct.new(occurred_on: today, id: 3, duration: 0),
      OpenStruct.new(occurred_on: today, id: 2, duration: 60)
    ]
    presenter = build_presenter(activities: activities, period: "today", start_date: today, end_date: today)
    recent = presenter.recent_activities
    assert_equal [ 3, 2, 1 ], recent.map(&:id)
  end

  test "duration_buckets returns 24 hourly buckets for today" do
    today = Date.today
    activities = [
      OpenStruct.new(occurred_on: today, duration: 3600, created_at: Time.now.change(hour: 9), sense_id: 1, extension_id: 1),
      OpenStruct.new(occurred_on: today, duration: 1800, created_at: Time.now.change(hour: 14), sense_id: 1, extension_id: 1)
    ]
    presenter = build_presenter(activities: activities, period: "today", start_date: today, end_date: today)
    buckets = presenter.duration_buckets
    assert_equal 24, buckets.size
    assert_equal 60.0, buckets[9][:total]
    assert_equal 30.0, buckets[14][:total]
    assert_equal 0, buckets[0][:total]
    assert_equal "9", buckets[9][:label]
    assert_equal 1, buckets[9][:sense_values].size
    assert_equal 60.0, buckets[9][:sense_values].first[:value]
  end

  test "duration_buckets returns 7 daily buckets for week" do
    week_start = Date.today.beginning_of_week
    activities = [
      OpenStruct.new(occurred_on: week_start, duration: 3600, sense_id: 1, extension_id: 1),
      OpenStruct.new(occurred_on: week_start + 2, duration: 7200, sense_id: 1, extension_id: 1)
    ]
    presenter = build_presenter(activities: activities, period: "week", start_date: week_start, end_date: week_start + 6)
    buckets = presenter.duration_buckets
    assert_equal 7, buckets.size
    assert_equal 60.0, buckets[0][:total]
    assert_equal 120.0, buckets[2][:total]
    assert_equal 0, buckets[1][:total]
    assert_equal week_start.strftime("%a"), buckets[0][:label]
    assert_equal 1, buckets[0][:sense_values].size
  end

  test "duration_buckets returns daily buckets for month" do
    month_start = Date.new(2025, 1, 1)
    month_end = Date.new(2025, 1, 31)
    activities = [
      OpenStruct.new(occurred_on: month_start, duration: 1800, sense_id: 1, extension_id: 1)
    ]
    presenter = build_presenter(activities: activities, period: "month", start_date: month_start, end_date: month_end)
    buckets = presenter.duration_buckets
    assert_equal 31, buckets.size
    assert_equal 30.0, buckets[0][:total]
    assert_equal 0, buckets[1][:total]
    assert_equal "1", buckets[0][:label]
  end

  test "duration_buckets groups multiple senses per bucket" do
    week_start = Date.today.beginning_of_week
    activities = [
      OpenStruct.new(occurred_on: week_start, duration: 3600, sense_id: 1, extension_id: 1),
      OpenStruct.new(occurred_on: week_start, duration: 1800, sense_id: 2, extension_id: 2)
    ]
    senses = [
      OpenStruct.new(id: 1, color: "#FF0000"),
      OpenStruct.new(id: 2, color: "#00FF00")
    ]
    presenter = build_presenter(activities: activities, period: "week", start_date: week_start, end_date: week_start + 6, senses: senses)
    buckets = presenter.duration_buckets
    assert_equal 90.0, buckets[0][:total]
    assert_equal 2, buckets[0][:sense_values].size
    colors = buckets[0][:sense_values].map { |sv| sv[:color] }
    assert_includes colors, "#FF0000"
    assert_includes colors, "#00FF00"
  end

  test "duration_buckets returns empty array for unknown period" do
    presenter = build_presenter(activities: [], period: "quarter", start_date: Date.today, end_date: Date.today)
    assert_equal [], presenter.duration_buckets
  end

  test "total_duration returns sum of all activity durations" do
    week_start = Date.today.beginning_of_week
    activities = [
      OpenStruct.new(occurred_on: week_start, duration: 3600, sense_id: 1, extension_id: 1),
      OpenStruct.new(occurred_on: week_start + 1, duration: 1800, sense_id: 2, extension_id: 2)
    ]
    presenter = build_presenter(activities: activities, period: "week", start_date: week_start, end_date: week_start + 6)
    assert_equal 5400, presenter.total_duration
  end

  test "total_duration returns 0 when there are no activities" do
    presenter = build_presenter(activities: [], period: "week", start_date: Date.today, end_date: Date.today + 6)
    assert_equal 0, presenter.total_duration
  end

  test "max_bucket_value returns the highest bucket value" do
    week_start = Date.today.beginning_of_week
    activities = [
      OpenStruct.new(occurred_on: week_start, duration: 3600, sense_id: 1, extension_id: 1),
      OpenStruct.new(occurred_on: week_start + 1, duration: 7200, sense_id: 1, extension_id: 1)
    ]
    presenter = build_presenter(activities: activities, period: "week", start_date: week_start, end_date: week_start + 6)
    assert_equal 120.0, presenter.max_bucket_value
  end

  test "max_bucket_value returns 1.0 when all buckets are zero" do
    week_start = Date.today.beginning_of_week
    presenter = build_presenter(activities: [], period: "week", start_date: week_start, end_date: week_start + 6)
    assert_equal 1.0, presenter.max_bucket_value
  end

  private

  def build_presenter(activities:, period:, start_date:, end_date:, senses: [])
    DashboardPresenter.new(
      senses: senses,
      impact_ratios: {},
      activities: activities,
      extensions: [],
      period: period,
      start_date: start_date,
      end_date: end_date
    )
  end
end
