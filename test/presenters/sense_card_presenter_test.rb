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
    # With ratio > equal distribution, should have overflow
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

  test "calculates progress width" do
    width = @presenter.progress_width
    assert_kind_of Numeric, width
    assert width >= 0
    assert width <= 100
  end

  test "returns top extensions" do
    extensions = @presenter.top_extensions
    assert_kind_of Array, extensions
    assert extensions.size <= 3
  end
end
