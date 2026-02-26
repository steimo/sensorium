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

  test "timeline_segments returns 24 hour segments for day period" do
    today = Date.today
    activities = [ OpenStruct.new(occurred_on: today, id: 1, duration: 7200) ]  # 2 hours
    presenter = build_presenter(activities: activities, period: "today", start_date: today, end_date: today)
    segments = presenter.timeline_segments
    assert_equal 24, segments.size
    assert_equal 100, segments[0][:fill_percentage]
    assert_equal 100, segments[1][:fill_percentage]
    assert_equal 0,   segments[2][:fill_percentage]
    assert segments[0][:show_label]
    assert segments[6][:show_label]
    assert_not segments[1][:show_label]
  end

  test "timeline_segments returns 7 weekday segments for week period" do
    monday = Date.today.beginning_of_week
    activities = [ OpenStruct.new(occurred_on: monday, id: 1, duration: 3600) ]
    presenter = build_presenter(activities: activities, period: "week",
                                start_date: monday, end_date: monday + 6)
    segments = presenter.timeline_segments
    assert_equal 7, segments.size
    assert_equal "Mon", segments[0][:label]
    assert_equal "Sun", segments[6][:label]
    assert_equal (3600 / 86400.0 * 100).round, segments[0][:fill_percentage]
    assert_equal 0, segments[1][:fill_percentage]
    segments.each { |s| assert s[:show_label] }
  end

  test "timeline_segments returns one segment per calendar day for month period" do
    start_date = Date.today.beginning_of_month
    end_date   = Date.today.end_of_month
    activities = [ OpenStruct.new(occurred_on: start_date, id: 1, duration: 1800) ]
    presenter = build_presenter(activities: activities, period: "month",
                                start_date: start_date, end_date: end_date)
    segments = presenter.timeline_segments
    assert_equal (end_date.day), segments.size
    assert_equal (1800 / 86400.0 * 100).round, segments[0][:fill_percentage]
    assert_equal 0, segments[1][:fill_percentage]
    assert segments[0][:show_label]  # day 1 is always shown
  end

  test "timeline_segments are empty when no activities" do
    today = Date.today
    presenter = build_presenter(activities: [], period: "today", start_date: today, end_date: today)
    segments = presenter.timeline_segments
    assert segments.all? { |s| s[:fill_percentage] == 0 }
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
