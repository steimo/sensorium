require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "format_duration returns '0 sec' for zero" do
    assert_equal "0 sec", format_duration(0)
  end

  test "format_duration returns '0 sec' for negative values" do
    assert_equal "0 sec", format_duration(-5)
  end

  test "format_duration returns seconds only when under one minute" do
    assert_equal "30 sec", format_duration(30)
    assert_equal "45 sec", format_duration(45)
  end

  test "format_duration returns minutes only when exact minutes under one hour" do
    assert_equal "1 min", format_duration(60)
    assert_equal "2 min", format_duration(120)
  end

  test "format_duration returns hours only when exact hours" do
    assert_equal "1 hr", format_duration(3600)
    assert_equal "2 hr", format_duration(7200)
  end

  test "format_duration returns hours and minutes when no leftover seconds" do
    assert_equal "1 hr 30 min", format_duration(5400)
    assert_equal "2 hr 15 min", format_duration(8100)
  end

  test "format_duration returns hours, minutes, and seconds when all present" do
    assert_equal "1 hr 30 min 30 sec", format_duration(5430)
  end

  test "format_duration returns minutes and seconds when no hours" do
    assert_equal "1 min 30 sec", format_duration(90)
    assert_equal "2 min 15 sec", format_duration(135)
  end
end
