require "test_helper"

class DashboardPresenterTest < ActiveSupport::TestCase
  def setup
    @user = users(:default_user)
    service = DashboardService.new(@user)

    @presenter = DashboardPresenter.new(
      senses: service.senses,
      impact_ratios: service.impact_ratios,
      activities: service.activities,
      extensions: service.extensions
    )
  end

  test "calculates grid classes for different sense counts" do
    senses = [ OpenStruct.new(id: 1) ]
    presenter = DashboardPresenter.new(
      senses: senses,
      impact_ratios: {},
      activities: [],
      extensions: []
    )
    assert_equal "grid-cols-1", presenter.grid_classes

    senses = [ OpenStruct.new(id: 1), OpenStruct.new(id: 2), OpenStruct.new(id: 3) ]
    presenter = DashboardPresenter.new(
      senses: senses,
      impact_ratios: {},
      activities: [],
      extensions: []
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

  test "recent_activities orders by started_at then id descending for consistent tiebreaking" do
    now = Time.current
    activities = [
      OpenStruct.new(started_at: now, id: 1, duration: 30),
      OpenStruct.new(started_at: now, id: 3, duration: 0),
      OpenStruct.new(started_at: now, id: 2, duration: 60)
    ]
    presenter = build_presenter(activities: activities)
    recent = presenter.recent_activities
    assert_equal [ 3, 2, 1 ], recent.map(&:id)
  end

  test "balance_label returns today label when selected_date is today" do
    presenter = build_presenter(activities: [], selected_date: Date.today)
    assert_equal "Today's balance", presenter.balance_label
  end

  test "balance_date_hint returns formatted date when selected_date is today" do
    presenter = build_presenter(activities: [], selected_date: Date.today)
    assert_equal Date.today.strftime("%a, %b %-d"), presenter.balance_date_hint
  end

  test "balance_label returns formatted date label when selected_date is not today" do
    past_date = Date.new(2024, 1, 1)
    presenter = build_presenter(activities: [], selected_date: past_date)
    assert_equal past_date.strftime("%-d %b %Y, %A"), presenter.balance_label
  end

  test "balance_date_hint returns nil when selected_date is not today" do
    past_date = Date.new(2024, 1, 1)
    presenter = build_presenter(activities: [], selected_date: past_date)
    assert_nil presenter.balance_date_hint
  end

  test "selected_date defaults to today" do
    presenter = DashboardPresenter.new(
      senses: [],
      impact_ratios: {},
      activities: [],
      extensions: []
    )
    assert_equal Date.today, presenter.selected_date
  end

  test "selected_date reflects the passed date" do
    past_date = Date.new(2024, 5, 15)
    presenter = DashboardPresenter.new(
      senses: [],
      impact_ratios: {},
      activities: [],
      extensions: [],
      selected_date: past_date
    )
    assert_equal past_date, presenter.selected_date
  end

  test "no_senses? returns true when senses are empty" do
    presenter = build_presenter(activities: [], senses: [])
    assert presenter.no_senses?
  end

  test "no_senses? returns false when senses are present" do
    senses = [ OpenStruct.new(id: 1) ]
    presenter = build_presenter(activities: [], senses: senses)
    assert_not presenter.no_senses?
  end

  private

  def build_presenter(activities:, senses: [], selected_date: Date.today)
    DashboardPresenter.new(
      senses: senses,
      impact_ratios: {},
      activities: activities,
      extensions: [],
      selected_date: selected_date
    )
  end
end
