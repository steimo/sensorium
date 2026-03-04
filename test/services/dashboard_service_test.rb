require "test_helper"

class DashboardServiceTest < ActiveSupport::TestCase
  def setup
    @user = users(:default_user)
    @service = DashboardService.new(@user)
  end

  test "loads user's senses with associations" do
    senses = @service.senses
    assert_not_nil senses
    assert_kind_of ActiveRecord::Relation, senses
  end

  test "calculates sense durations" do
    durations = @service.sense_durations
    assert_kind_of Hash, durations
  end

  test "calculates total duration" do
    total = @service.total_duration
    assert_kind_of Integer, total
    assert total >= 0
  end

  test "calculates impact ratios" do
    ratios = @service.impact_ratios
    assert_kind_of Hash, ratios

    if @service.senses.any?
      sum = ratios.values.sum
      assert_in_delta 1.0, sum, 0.01
    end
  end

  test "calculates equal distribution when no activities" do
    skip("Fix later")
    user_no_activities = User.create!(email: "test@example.com", password: "password")
    sense1 = user_no_activities.senses.create!(name: "Sight", color: "#FF0000")
    sense2 = user_no_activities.senses.create!(name: "Sound", color: "#00FF00")

    service = DashboardService.new(user_no_activities)
    ratios = service.impact_ratios

    assert_in_delta 0.5, ratios[sense1.id], 0.01
    assert_in_delta 0.5, ratios[sense2.id], 0.01
  end

  test "gets activities for today" do
    activities = @service.activities
    assert_not_nil activities
    activities.each do |activity|
      assert activity.started_at >= Date.today.beginning_of_day
      assert activity.started_at <= Date.today.end_of_day
    end
  end

  test "uses today as date range" do
    assert_equal Date.today, @service.start_date
    assert_equal Date.today, @service.end_date
  end

  test "gets user extensions with impacts" do
    extensions = @service.extensions
    assert_not_nil extensions
  end

  test "timeline_data returns a hash keyed by sense id" do
    data = @service.timeline_data
    assert_kind_of Hash, data
    @service.senses.each do |sense|
      assert data.key?(sense.id), "Expected timeline_data to have key for sense #{sense.id}"
      assert_kind_of Hash, data[sense.id]
    end
  end

  test "timeline_data aggregates durations by date within TIMELINE_DAYS window" do
    user = @user
    sense = user.senses.first
    extension = user.extensions.first
    return unless sense && extension

    today = Date.today
    started = today.beginning_of_day + 10.hours
    ended   = started + 1.hour

    activity = user.activities.create!(
      sense: sense,
      extension: extension,
      started_at: started,
      ended_at: ended
    )

    service = DashboardService.new(user)
    data = service.timeline_data

    assert data[sense.id][today.iso8601].to_i >= 3600
  ensure
    activity&.destroy
  end

  test "timeline_data excludes activities older than TIMELINE_DAYS" do
    user = @user
    sense = user.senses.first
    extension = user.extensions.first
    return unless sense && extension

    old_date = Date.today - (DashboardService::TIMELINE_DAYS + 1).days
    activity = user.activities.create!(
      sense: sense,
      extension: extension,
      started_at: old_date.beginning_of_day + 9.hours,
      ended_at:   old_date.beginning_of_day + 10.hours
    )

    service = DashboardService.new(user)
    data = service.timeline_data

    refute data[sense.id].key?(old_date.iso8601), "Old activity should not appear in timeline"
  ensure
    activity&.destroy
  end
end
