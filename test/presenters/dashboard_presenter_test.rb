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

  test "timeline_segments returns 24 segments for today period" do
    today = Date.today
    presenter = build_presenter(activities: [], period: "today", start_date: today, end_date: today)
    segments = presenter.timeline_segments
    assert_equal 24, segments.size
    assert_equal "0", segments.first[:label]
    assert_equal "23", segments.last[:label]
    segments.each do |s|
      assert s[:fill] >= 0.0
      assert s[:fill] <= 1.0
    end
  end

  test "timeline_segments buckets activity duration by hour for today period" do
    today = Date.today
    activity = OpenStruct.new(occurred_on: today, duration: 1800, created_at: Time.now.change(hour: 9))
    presenter = build_presenter(activities: [ activity ], period: "today", start_date: today, end_date: today)
    segments = presenter.timeline_segments
    hour_9 = segments[9]
    assert_equal 1800, hour_9[:duration]
    assert_in_delta 0.5, hour_9[:fill], 0.01
  end

  test "timeline_segments caps fill at 1.0 for today period" do
    today = Date.today
    activity = OpenStruct.new(occurred_on: today, duration: 7200, created_at: Time.now.change(hour: 10))
    presenter = build_presenter(activities: [ activity ], period: "today", start_date: today, end_date: today)
    segments = presenter.timeline_segments
    assert_equal 1.0, segments[10][:fill]
  end

  test "timeline_segments excludes activities from other dates in hour buckets" do
    today = Date.today
    yesterday = today - 1
    activity_yesterday = OpenStruct.new(occurred_on: yesterday, duration: 3600, created_at: Time.now.change(hour: 9))
    presenter = build_presenter(activities: [ activity_yesterday ], period: "today", start_date: today, end_date: today)
    segments = presenter.timeline_segments
    assert_equal 0, segments[9][:duration]
    assert_equal 0.0, segments[9][:fill]
  end

  test "timeline_segments returns 7 segments for week period" do
    week_start = Date.today.beginning_of_week
    week_end = Date.today.end_of_week
    presenter = build_presenter(activities: [], period: "week", start_date: week_start, end_date: week_end)
    segments = presenter.timeline_segments
    assert_equal 7, segments.size
    assert_equal "Mon", segments.first[:label]
    assert_equal "Sun", segments.last[:label]
  end

  test "timeline_segments fills week segments against 86400s ceiling" do
    week_start = Date.today.beginning_of_week
    week_end = Date.today.end_of_week
    monday = week_start
    tuesday = week_start + 1
    activities = [
      OpenStruct.new(occurred_on: monday, duration: 43200, created_at: monday.to_time),
      OpenStruct.new(occurred_on: tuesday, duration: 21600, created_at: tuesday.to_time)
    ]
    presenter = build_presenter(activities: activities, period: "week", start_date: week_start, end_date: week_end)
    segments = presenter.timeline_segments
    assert_in_delta 0.5, segments[0][:fill], 0.01
    assert_in_delta 0.25, segments[1][:fill], 0.01
  end

  test "timeline_segments caps week fill at 1.0 when duration exceeds 86400s" do
    week_start = Date.today.beginning_of_week
    week_end = Date.today.end_of_week
    activity = OpenStruct.new(occurred_on: week_start, duration: 90000, created_at: week_start.to_time)
    presenter = build_presenter(activities: [ activity ], period: "week", start_date: week_start, end_date: week_end)
    segments = presenter.timeline_segments
    assert_equal 1.0, segments[0][:fill]
  end

  test "timeline_segments returns correct number of segments for month period" do
    month_start = Date.today.beginning_of_month
    month_end = Date.today.end_of_month
    presenter = build_presenter(activities: [], period: "month", start_date: month_start, end_date: month_end)
    segments = presenter.timeline_segments
    assert_equal month_end.day, segments.size
    assert_equal "1", segments.first[:label]
  end

  test "timeline_segments fills month segments against 86400s ceiling" do
    month_start = Date.today.beginning_of_month
    month_end = Date.today.end_of_month
    day1 = month_start
    day2 = month_start + 1
    activities = [
      OpenStruct.new(occurred_on: day1, duration: 43200, created_at: day1.to_time),
      OpenStruct.new(occurred_on: day2, duration: 21600, created_at: day2.to_time)
    ]
    presenter = build_presenter(activities: activities, period: "month", start_date: month_start, end_date: month_end)
    segments = presenter.timeline_segments
    assert_in_delta 0.5, segments[0][:fill], 0.01
    assert_in_delta 0.25, segments[1][:fill], 0.01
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
