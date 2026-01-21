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

  test "activity_frequency_progress for today with 60 minutes of 120 minute goal" do
    activities = [ create_activity(duration: 60 * 60, occurred_on: @today) ]
    presenter = create_presenter(period: "today", activities: activities, total_senses: 5)
    assert_equal 50, presenter.activity_frequency_progress
  end

  test "activity_frequency_progress for today with 120 minutes of 120 minute goal" do
    activities = [ create_activity(duration: 120 * 60, occurred_on: @today) ]
    presenter = create_presenter(period: "today", activities: activities, total_senses: 5)
    assert_equal 100, presenter.activity_frequency_progress
  end

  test "activity_frequency_progress for today with 180 minutes caps at 100" do
    activities = [ create_activity(duration: 180 * 60, occurred_on: @today) ]
    presenter = create_presenter(period: "today", activities: activities, total_senses: 5)
    assert_equal 100, presenter.activity_frequency_progress
  end

  test "activity_frequency_progress for today with no activities" do
    presenter = create_presenter(period: "today", activities: [])
    assert_equal 0, presenter.activity_frequency_progress
  end

  test "activity_frequency_label for today with 60 minutes" do
    activities = [ create_activity(duration: 60 * 60, occurred_on: @today) ]
    presenter = create_presenter(period: "today", activities: activities, total_senses: 5)
    assert_equal "60/120 min", presenter.activity_frequency_label
  end

  test "daily goal scales with number of senses" do
    activities = [ create_activity(duration: 200 * 60, occurred_on: @today) ]
    presenter = create_presenter(period: "today", activities: activities, total_senses: 3)
    assert_equal 100, presenter.activity_frequency_progress
    assert_equal "200/200 min", presenter.activity_frequency_label
  end

  test "activity_frequency_progress for week with 4 days active" do
    week_start = @today.beginning_of_week
    activities = [
      create_activity(occurred_on: week_start),
      create_activity(occurred_on: week_start + 2),
      create_activity(occurred_on: week_start + 4),
      create_activity(occurred_on: week_start + 6)
    ]
    presenter = create_presenter(
      period: "week",
      activities: activities,
      start_date: week_start,
      end_date: week_start + 6
    )
    assert_equal 57, presenter.activity_frequency_progress
  end

  test "activity_frequency_progress for week with multiple activities on same day" do
    week_start = @today.beginning_of_week
    activities = [
      create_activity(occurred_on: week_start),
      create_activity(occurred_on: week_start),
      create_activity(occurred_on: week_start + 2)
    ]
    presenter = create_presenter(
      period: "week",
      activities: activities,
      start_date: week_start,
      end_date: week_start + 6
    )
    assert_equal 29, presenter.activity_frequency_progress
  end

  test "activity_frequency_label for week with 4 days active" do
    week_start = @today.beginning_of_week
    activities = [
      create_activity(occurred_on: week_start),
      create_activity(occurred_on: week_start + 2),
      create_activity(occurred_on: week_start + 4),
      create_activity(occurred_on: week_start + 6)
    ]
    presenter = create_presenter(
      period: "week",
      activities: activities,
      start_date: week_start,
      end_date: week_start + 6
    )
    assert_equal "4/7 days active", presenter.activity_frequency_label
  end

  test "activity_frequency_progress for month with 12 days active in 31 day month" do
    month_start = Date.new(2024, 1, 1)
    month_end = Date.new(2024, 1, 31)
    activities = (0..11).map { |i| create_activity(occurred_on: month_start + i) }
    presenter = create_presenter(
      period: "month",
      activities: activities,
      start_date: month_start,
      end_date: month_end
    )
    assert_equal 39, presenter.activity_frequency_progress
  end

  test "activity_frequency_progress for month with 14 days active in 28 day month" do
    month_start = Date.new(2025, 2, 1)
    month_end = Date.new(2025, 2, 28)
    activities = (0..13).map { |i| create_activity(occurred_on: month_start + i) }
    presenter = create_presenter(
      period: "month",
      activities: activities,
      start_date: month_start,
      end_date: month_end
    )
    assert_equal 50, presenter.activity_frequency_progress
  end

  test "activity_frequency_label for month with 12 days active in 31 day month" do
    month_start = Date.new(2024, 1, 1)
    month_end = Date.new(2024, 1, 31)
    activities = (0..11).map { |i| create_activity(occurred_on: month_start + i) }
    presenter = create_presenter(
      period: "month",
      activities: activities,
      start_date: month_start,
      end_date: month_end
    )
    assert_equal "12/31 days", presenter.activity_frequency_label
  end

  test "handles unknown period gracefully" do
    presenter = create_presenter(period: "quarter", activities: [])
    assert_equal 0, presenter.activity_frequency_progress
    assert_equal "No data", presenter.activity_frequency_label
  end

  test "handles nil period gracefully" do
    presenter = create_presenter(period: nil, activities: [])
    assert_equal 0, presenter.activity_frequency_progress
    assert_equal "No data", presenter.activity_frequency_label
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
