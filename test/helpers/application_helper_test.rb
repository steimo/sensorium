require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "format_duration returns '0 min' for zero" do
    assert_equal "0 min", format_duration(0)
  end

  test "format_duration returns '0 min' for negative values" do
    assert_equal "0 min", format_duration(-5)
  end

  test "format_duration returns minutes only when under one hour" do
    assert_equal "30 min", format_duration(30)
    assert_equal "45 min", format_duration(45)
  end

  test "format_duration returns hours only when exact hours" do
    assert_equal "1 hr", format_duration(60)
    assert_equal "2 hr", format_duration(120)
  end

  test "format_duration returns hours and minutes when both present" do
    assert_equal "1 hr 30 min", format_duration(90)
    assert_equal "2 hr 15 min", format_duration(135)
  end
end
