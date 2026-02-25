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

  test "activity_slots returns duration sums per day for the period" do
    monday = Date.today.beginning_of_week
    activities = [
      OpenStruct.new(occurred_on: monday,     duration: 1800),
      OpenStruct.new(occurred_on: monday,     duration: 600),
      OpenStruct.new(occurred_on: monday + 2, duration: 3600)
    ]
    presenter = build_presenter(activities: activities, period: "week",
                                start_date: monday, end_date: monday + 6)
    slots = presenter.activity_slots
    assert_equal 7, slots.size
    assert_equal 2400, slots[0]  # monday: 1800 + 600
    assert_equal 0,    slots[1]  # tuesday: no activity
    assert_equal 3600, slots[2]  # wednesday: 3600
    assert_equal 0,    slots[3]  # thursday: no activity
  end

  test "max_slot_duration returns the largest duration slot" do
    today = Date.today
    activities = [
      OpenStruct.new(occurred_on: today, duration: 900),
      OpenStruct.new(occurred_on: today, duration: 300)
    ]
    presenter = build_presenter(activities: activities, period: "today",
                                start_date: today, end_date: today)
    assert_equal 1200, presenter.max_slot_duration
  end

  test "max_slot_duration returns at least 1 when there are no activities" do
    today = Date.today
    presenter = build_presenter(activities: [], period: "today",
                                start_date: today, end_date: today)
    assert_equal 1, presenter.max_slot_duration
  end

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
