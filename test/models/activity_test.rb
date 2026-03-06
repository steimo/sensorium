require "test_helper"

class ActivityTest < ActiveSupport::TestCase
  test "duration is computed from started_at and ended_at" do
    activity = activities(:reading)
    assert_equal (activity.ended_at - activity.started_at).to_i, activity.duration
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

  test "is invalid without ended_at" do
    activity = Activity.new(
      user: users(:default_user),
      extension: extensions(:extension1),
      sense: senses(:sense1),
      started_at: Time.current
    )
    assert_not activity.valid?
    assert_includes activity.errors[:ended_at], "can't be blank"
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

  test "active_dates_for_year returns dates of activities in the given year" do
    user = users(:default_user)
    dates = Activity.where(user: user).active_dates_for_year(2024)
    assert_kind_of Set, dates
    assert dates.include?(Date.new(2024, 5, 15))
  end

  test "active_dates_for_year returns an empty set when no activities exist for the year" do
    user = users(:default_user)
    dates = Activity.where(user: user).active_dates_for_year(1900)
    assert_empty dates
  end

  test "active_dates_for_year does not include activities outside the given year" do
    user = users(:default_user)
    dates = Activity.where(user: user).active_dates_for_year(2024)
    dates.each { |d| assert_equal 2024, d.year }
  end
end
