require "test_helper"

class SenseCardPresenterTest < ActiveSupport::TestCase
  def setup
    @sense = OpenStruct.new(id: 1, name: "Sight", color: "#FF0000")
    @presenter = SenseCardPresenter.new(
      sense: @sense,
      index: 0,
      total_senses: 3,
      impact_ratio: 0.5,
      activities: [],
      extensions: []
    )
  end

  test "calculates opacity correctly" do
    opacity = @presenter.opacity
    assert_kind_of Float, opacity
    assert opacity >= 0
  end

  test "checks if has overflow" do
    assert @presenter.has_overflow?
  end

  test "checks if first" do
    assert @presenter.first?

    presenter = SenseCardPresenter.new(
      sense: @sense, index: 1, total_senses: 3, impact_ratio: 0.5, activities: [], extensions: []
    )
    assert_not presenter.first?
  end

  test "checks if last" do
    assert_not @presenter.last?

    presenter = SenseCardPresenter.new(
      sense: @sense, index: 2, total_senses: 3, impact_ratio: 0.5, activities: [], extensions: []
    )
    assert presenter.last?
  end

  test "returns ratio as percentage" do
    percentage = @presenter.ratio_percentage
    assert_equal 50, percentage
  end

  test "calculates progress width based on daily target" do
    # Create activities for today
    today_activity_1 = OpenStruct.new(
      id: 1,
      sense_id: @sense.id,
      duration: 600, # 10 minutes
      occurred_on: Date.today,
      extension_id: 1
    )
    today_activity_2 = OpenStruct.new(
      id: 2,
      sense_id: @sense.id,
      duration: 600, # 10 minutes
      occurred_on: Date.today,
      extension_id: 1
    )
    
    # Create an activity from yesterday (should not count)
    yesterday_activity = OpenStruct.new(
      id: 3,
      sense_id: @sense.id,
      duration: 1800, # 30 minutes
      occurred_on: Date.yesterday,
      extension_id: 1
    )

    presenter = SenseCardPresenter.new(
      sense: @sense,
      index: 0,
      total_senses: 3,
      impact_ratio: 0.5,
      activities: [ today_activity_1, today_activity_2, yesterday_activity ],
      extensions: []
    )

    # 20 minutes today / 30 minute target = 66.67% rounded to 67
    width = presenter.progress_width
    assert_equal 67, width
    assert width <= 100
  end

  test "progress width caps at 100 when exceeding daily target" do
    # Create activities totaling more than 30 minutes today
    activities = 4.times.map do |i|
      OpenStruct.new(
        id: i,
        sense_id: @sense.id,
        duration: 900, # 15 minutes each = 60 minutes total
        occurred_on: Date.today,
        extension_id: 1
      )
    end

    presenter = SenseCardPresenter.new(
      sense: @sense,
      index: 0,
      total_senses: 3,
      impact_ratio: 0.5,
      activities: activities,
      extensions: []
    )

    width = presenter.progress_width
    assert_equal 100, width
  end

  test "calculates today_minutes correctly" do
    today_activity = OpenStruct.new(
      id: 1,
      sense_id: @sense.id,
      duration: 1200, # 20 minutes
      occurred_on: Date.today,
      extension_id: 1
    )
    yesterday_activity = OpenStruct.new(
      id: 2,
      sense_id: @sense.id,
      duration: 600, # 10 minutes (should not count)
      occurred_on: Date.yesterday,
      extension_id: 1
    )

    presenter = SenseCardPresenter.new(
      sense: @sense,
      index: 0,
      total_senses: 3,
      impact_ratio: 0.5,
      activities: [ today_activity, yesterday_activity ],
      extensions: []
    )

    assert_equal 20.0, presenter.today_minutes
  end

  test "returns today progress label" do
    today_activity = OpenStruct.new(
      id: 1,
      sense_id: @sense.id,
      duration: 1200, # 20 minutes
      occurred_on: Date.today,
      extension_id: 1
    )

    presenter = SenseCardPresenter.new(
      sense: @sense,
      index: 0,
      total_senses: 3,
      impact_ratio: 0.5,
      activities: [ today_activity ],
      extensions: []
    )

    label = presenter.today_progress_label
    assert_equal "20/30 min today", label
  end

  test "returns top extensions" do
    extensions = @presenter.top_extensions
    assert_kind_of Array, extensions
    assert extensions.size <= 3
  end
end
