require "test_helper"

class ActivityTest < ActiveSupport::TestCase
  test "duration is computed from started_at and ended_at" do
    activity = activities(:reading)
    assert_equal (activity.ended_at - activity.started_at).to_i, activity.duration
  end

  test "duration is nil when ended_at is not set" do
    activity = Activity.new(started_at: Time.current)
    assert_nil activity.duration
  end

  test "duration_in_hours converts seconds to hours" do
    activity = activities(:reading)
    assert_equal activity.duration / 3600.0, activity.duration_in_hours
  end

  test "duration_in_minutes converts seconds to minutes" do
    activity = activities(:reading)
    assert_equal activity.duration / 60.0, activity.duration_in_minutes
  end

  test "duration_in_seconds returns duration as integer" do
    activity = activities(:reading)
    assert_equal activity.duration.to_i, activity.duration_in_seconds
  end

  test "validates ended_at must be after started_at" do
    activity = Activity.new(
      user: users(:default_user),
      extension: extensions(:extension1),
      sense: senses(:sense1),
      started_at: Time.current,
      ended_at: 1.hour.ago
    )
    assert_not activity.valid?
    assert_includes activity.errors[:ended_at], "must be greater than #{activity.started_at}"
  end

  test "is valid without ended_at" do
    activity = Activity.new(
      user: users(:default_user),
      extension: extensions(:extension1),
      sense: senses(:sense1),
      started_at: Time.current
    )
    assert activity.valid?
  end

  test "duration_display_unit returns hours when duration is divisible by 3600" do
    started = Time.current
    activity = Activity.new(started_at: started, ended_at: started + 7200)
    assert_equal "hours", activity.duration_display_unit
  end

  test "duration_display_unit returns minutes when duration is divisible by 60 but not 3600" do
    started = Time.current
    activity = Activity.new(started_at: started, ended_at: started + 5400)
    assert_equal "minutes", activity.duration_display_unit
  end

  test "duration_display_unit returns seconds when duration has sub-minute remainder" do
    started = Time.current
    activity = Activity.new(started_at: started, ended_at: started + 5430)
    assert_equal "seconds", activity.duration_display_unit
  end

  test "duration_display_value returns hours when unit is hours" do
    started = Time.current
    activity = Activity.new(started_at: started, ended_at: started + 7200)
    assert_equal 2, activity.duration_display_value
  end

  test "duration_display_value returns minutes when unit is minutes" do
    started = Time.current
    activity = Activity.new(started_at: started, ended_at: started + 5400)
    assert_equal 90, activity.duration_display_value
  end

  test "duration_display_value returns seconds when unit is seconds" do
    started = Time.current
    activity = Activity.new(started_at: started, ended_at: started + 5430)
    assert_equal 5430, activity.duration_display_value
  end
end
