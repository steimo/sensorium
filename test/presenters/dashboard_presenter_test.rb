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

  test "balance_label returns current date followed by Balance" do
    label = @presenter.balance_label
    assert_equal "Today's balance - #{Date.today.strftime("%b %-d, %Y")}", label
  end

  test "timeline_data_for_js returns valid JSON with required keys" do
    senses = [ OpenStruct.new(id: 1, name: "Sight", color: "#FF0000") ]
    timeline_data = { 1 => { Date.today.iso8601 => 3600 } }
    presenter = DashboardPresenter.new(
      senses: senses,
      impact_ratios: {},
      activities: [],
      extensions: [],
      timeline_data: timeline_data
    )

    json = presenter.timeline_data_for_js
    parsed = JSON.parse(json)

    assert parsed.key?("senses"), "JSON must contain 'senses'"
    assert parsed.key?("data"), "JSON must contain 'data'"
    assert parsed.key?("today"), "JSON must contain 'today'"
    assert parsed.key?("days"), "JSON must contain 'days'"
    assert_equal Date.today.iso8601, parsed["today"]
    assert_equal DashboardService::TIMELINE_DAYS, parsed["days"]
    assert_equal 1, parsed["senses"].length
    assert_equal "Sight", parsed["senses"].first["name"]
    assert_equal "#FF0000", parsed["senses"].first["color"]
  end

  test "timeline_data_for_js defaults to empty hash when timeline_data not provided" do
    presenter = build_presenter(activities: [])
    json = presenter.timeline_data_for_js
    parsed = JSON.parse(json)
    assert_equal({}, parsed["data"])
  end

  private

  def build_presenter(activities:, senses: [])
    DashboardPresenter.new(
      senses: senses,
      impact_ratios: {},
      activities: activities,
      extensions: []
    )
  end
end
