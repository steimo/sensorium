require "test_helper"

class ActivityTest < ActiveSupport::TestCase
  test "duration_in_hours converts minutes to hours" do
    activity = activities(:reading)
    assert_equal activity.duration / 60.0, activity.duration_in_hours
  end

  test "duration_in_minutes returns duration as float" do
    activity = activities(:reading)
    assert_equal activity.duration.to_f, activity.duration_in_minutes
  end

  test "validates duration is at most 1440 minutes" do
    activity = Activity.new(
      user: users(:default_user),
      extension: extensions(:extension1),
      sense: senses(:sense1),
      duration: 1441,
      occurred_on: Date.today
    )
    assert_not activity.valid?
    assert_includes activity.errors[:duration], "must be less than or equal to 1440"
  end

  test "validates duration allows up to 1440 minutes" do
    activity = Activity.new(
      user: users(:default_user),
      extension: extensions(:extension1),
      sense: senses(:sense1),
      duration: 1440,
      occurred_on: Date.today
    )
    assert activity.valid?
  end
end
