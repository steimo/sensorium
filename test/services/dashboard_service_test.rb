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

  test "accepts a custom date as date range" do
    custom_date = Date.new(2024, 5, 15)
    service = DashboardService.new(@user, date: custom_date)
    assert_equal custom_date, service.start_date
    assert_equal custom_date, service.end_date
  end

  test "gets activities for the custom date" do
    custom_date = Date.new(2024, 5, 15)
    service = DashboardService.new(@user, date: custom_date)
    activities = service.activities
    activities.each do |activity|
      assert activity.started_at >= custom_date.beginning_of_day
      assert activity.started_at <= custom_date.end_of_day
    end
  end

  test "gets user extensions with impacts" do
    extensions = @service.extensions
    assert_not_nil extensions
  end

  test "includes secondary impact durations in sense_durations" do
    user = User.create!(email: "secondary@example.com", password: "password")
    sight = user.senses.create!(name: "Sight", color: "#FF0000")
    sound = user.senses.create!(name: "Sound", color: "#00FF00")
    touch = user.senses.create!(name: "Touch", color: "#0000FF")

    meditation = user.extensions.create!(name: "Meditation")
    meditation.impacts.create!(sense: sound, primary: true)
    meditation.impacts.create!(sense: touch, primary: false)

    activity_date = Date.new(2024, 6, 1)
    user.activities.create!(
      extension: meditation,
      sense: sound,
      started_at: activity_date.beginning_of_day + 8.hours,
      ended_at: activity_date.beginning_of_day + 9.hours
    )

    service = DashboardService.new(user, date: activity_date)
    durations = service.sense_durations

    assert_equal 3600, durations[sound.id], "Primary sense should have the full duration"
    assert_equal 3600, durations[touch.id], "Secondary sense should also have the full duration"
    assert_equal 0, durations[sight.id], "Unimpacted sense should have zero duration"
  end

  test "impact_ratios reflect secondary impacts" do
    user = User.create!(email: "ratios@example.com", password: "password")
    sight = user.senses.create!(name: "Sight", color: "#FF0000")
    sound = user.senses.create!(name: "Sound", color: "#00FF00")

    reading = user.extensions.create!(name: "Reading")
    reading.impacts.create!(sense: sight, primary: true)
    reading.impacts.create!(sense: sound, primary: false)

    activity_date = Date.new(2024, 6, 1)
    user.activities.create!(
      extension: reading,
      sense: sight,
      started_at: activity_date.beginning_of_day + 10.hours,
      ended_at: activity_date.beginning_of_day + 12.hours
    )

    service = DashboardService.new(user, date: activity_date)
    ratios = service.impact_ratios

    assert_in_delta 0.5, ratios[sight.id], 0.01, "Both senses should share equal ratio"
    assert_in_delta 0.5, ratios[sound.id], 0.01, "Both senses should share equal ratio"
  end

  test "sense_durations without secondary impacts only counts primary" do
    user = User.create!(email: "nosecondary@example.com", password: "password")
    sight = user.senses.create!(name: "Sight", color: "#FF0000")
    sound = user.senses.create!(name: "Sound", color: "#00FF00")

    reading = user.extensions.create!(name: "Reading")
    reading.impacts.create!(sense: sight, primary: true)

    activity_date = Date.new(2024, 6, 1)
    user.activities.create!(
      extension: reading,
      sense: sight,
      started_at: activity_date.beginning_of_day + 10.hours,
      ended_at: activity_date.beginning_of_day + 12.hours
    )

    service = DashboardService.new(user, date: activity_date)
    durations = service.sense_durations

    assert_equal 7200, durations[sight.id], "Primary sense should have the full duration"
    assert_equal 0, durations[sound.id], "Unimpacted sense should have zero duration"
  end
end
