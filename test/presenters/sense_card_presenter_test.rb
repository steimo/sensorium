require "test_helper"

class SenseCardPresenterTest < ActiveSupport::TestCase
  def setup
    @sense = OpenStruct.new(id: 1, name: "Sight", color: "#FF0000")
  end

  test "calculates opacity correctly" do
    presenter = create_presenter
    opacity = presenter.opacity
    assert_kind_of Float, opacity
    assert opacity >= 0
  end

  test "checks if has overflow" do
    presenter = create_presenter(impact_ratio: 0.5)
    assert presenter.has_overflow?
  end

  test "checks if first" do
    presenter = create_presenter(index: 0)
    assert presenter.first?

    presenter = create_presenter(index: 1)
    assert_not presenter.first?
  end

  test "checks if last" do
    presenter = create_presenter(index: 0, total_senses: 3)
    assert_not presenter.last?

    presenter = create_presenter(index: 2, total_senses: 3)
    assert presenter.last?
  end

  test "returns ratio as percentage" do
    presenter = create_presenter(impact_ratio: 0.5)
    percentage = presenter.ratio_percentage
    assert_equal 50, percentage
  end

  test "returns top extensions" do
    presenter = create_presenter
    extensions = presenter.top_extensions
    assert_kind_of Array, extensions
    assert extensions.size <= 3
  end

  test "handles activities correctly" do
    presenter = create_presenter(activities: [])
    assert_equal 0, presenter.total_duration
  end

  test "sense_activities includes activities from secondary impact extensions" do
    sense = OpenStruct.new(id: 10, name: "Touch", color: "#00FF00")
    ext_with_impact = OpenStruct.new(
      id: 100,
      impacts: [ OpenStruct.new(sense_id: 10) ]
    )
    ext_without_impact = OpenStruct.new(
      id: 200,
      impacts: [ OpenStruct.new(sense_id: 99) ]
    )
    activity_direct = create_activity(sense_id: 10, extension_id: 100, duration: 60)
    activity_secondary = create_activity(sense_id: 99, extension_id: 100, duration: 120)
    activity_unrelated = create_activity(sense_id: 99, extension_id: 200, duration: 300)

    presenter = create_presenter(
      sense: sense,
      activities: [ activity_direct, activity_secondary, activity_unrelated ],
      extensions: [ ext_with_impact, ext_without_impact ]
    )

    assert_equal 2, presenter.sense_activities.size
    assert_includes presenter.sense_activities, activity_direct
    assert_includes presenter.sense_activities, activity_secondary
    assert_not_includes presenter.sense_activities, activity_unrelated
  end

  test "total_duration includes secondary impact activity durations" do
    sense = OpenStruct.new(id: 10, name: "Touch", color: "#00FF00")
    ext = OpenStruct.new(id: 100, impacts: [ OpenStruct.new(sense_id: 10) ])
    activity_primary = create_activity(sense_id: 10, extension_id: 100, duration: 60)
    activity_secondary = create_activity(sense_id: 99, extension_id: 100, duration: 120)

    presenter = create_presenter(
      sense: sense,
      activities: [ activity_primary, activity_secondary ],
      extensions: [ ext ]
    )

    assert_equal 180, presenter.total_duration
  end

  private

  def create_presenter(
    sense: @sense,
    index: 0,
    total_senses: 3,
    impact_ratio: 0.5,
    activities: [],
    extensions: []
  )
    SenseCardPresenter.new(
      sense: sense,
      index: index,
      total_senses: total_senses,
      impact_ratio: impact_ratio,
      activities: activities,
      extensions: extensions
    )
  end

  def create_activity(sense_id: 1, duration: 60, started_at: Time.current, extension_id: 1)
    OpenStruct.new(
      sense_id: sense_id,
      duration: duration,
      started_at: started_at,
      extension_id: extension_id
    )
  end
end
