require "test_helper"

class ActivityTest < ActiveSupport::TestCase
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

  test "validates duration is at most 86400 seconds" do
    activity = Activity.new(
      user: users(:default_user),
      extension: extensions(:extension1),
      sense: senses(:sense1),
      duration: 86401,
      started_at: Time.current
    )
    assert_not activity.valid?
    assert_includes activity.errors[:duration], "must be less than or equal to 86400"
  end

  test "validates duration allows up to 86400 seconds" do
    activity = Activity.new(
      user: users(:default_user),
      extension: extensions(:extension1),
      sense: senses(:sense1),
      duration: 86400,
      started_at: Time.current
    )
    assert activity.valid?
  end

  test "duration_display_unit returns hours when duration is divisible by 3600" do
    activity = Activity.new(duration: 7200)
    assert_equal "hours", activity.duration_display_unit
  end

  test "duration_display_unit returns minutes when duration is divisible by 60 but not 3600" do
    activity = Activity.new(duration: 5400)
    assert_equal "minutes", activity.duration_display_unit
  end

  test "duration_display_unit returns seconds when duration has sub-minute remainder" do
    activity = Activity.new(duration: 5430)
    assert_equal "seconds", activity.duration_display_unit
  end

  test "duration_display_value returns hours when unit is hours" do
    activity = Activity.new(duration: 7200)
    assert_equal 2, activity.duration_display_value
  end

  test "duration_display_value returns minutes when unit is minutes" do
    activity = Activity.new(duration: 5400)
    assert_equal 90, activity.duration_display_value
  end

  test "duration_display_value returns seconds when unit is seconds" do
    activity = Activity.new(duration: 5430)
    assert_equal 5430, activity.duration_display_value
  end

  test "validates ended_at is after started_at" do
    activity = Activity.new(
      user: users(:default_user),
      extension: extensions(:extension1),
      sense: senses(:sense1),
      duration: 3600,
      started_at: Time.current,
      ended_at: Time.current - 1.hour
    )
    assert_not activity.valid?
    assert_includes activity.errors[:ended_at], "must be after started at"
  end

  test "validates ended_at cannot equal started_at" do
    now = Time.current
    activity = Activity.new(
      user: users(:default_user),
      extension: extensions(:extension1),
      sense: senses(:sense1),
      duration: 0,
      started_at: now,
      ended_at: now
    )
    assert_not activity.valid?
    assert_includes activity.errors[:ended_at], "must be after started at"
  end

  test "validates ended_at can be nil" do
    activity = Activity.new(
      user: users(:default_user),
      extension: extensions(:extension1),
      sense: senses(:sense1),
      duration: 3600,
      started_at: Time.current
    )
    assert activity.valid?
  end
end
