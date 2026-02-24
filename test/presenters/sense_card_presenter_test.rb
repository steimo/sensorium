require "test_helper"

class SenseCardPresenterTest < ActiveSupport::TestCase
  def setup
    @sense = OpenStruct.new(id: 1, name: "Sight", color: "#FF0000")
    @today = Date.today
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

  test "handles unknown period gracefully" do
    presenter = create_presenter(period: "quarter", activities: [])
    assert_equal 0, presenter.total_duration
  end

  private

  def create_presenter(
    sense: @sense,
    index: 0,
    total_senses: 3,
    impact_ratio: 0.5,
    activities: [],
    extensions: [],
    period: "today",
    start_date: nil,
    end_date: nil
  )
    SenseCardPresenter.new(
      sense: sense,
      index: index,
      total_senses: total_senses,
      impact_ratio: impact_ratio,
      activities: activities,
      extensions: extensions,
      period: period,
      start_date: start_date || @today,
      end_date: end_date || @today
    )
  end

  def create_activity(sense_id: 1, duration: 60, occurred_on: Date.today, extension_id: 1)
    OpenStruct.new(
      sense_id: sense_id,
      duration: duration,
      occurred_on: occurred_on,
      extension_id: extension_id
    )
  end
end
