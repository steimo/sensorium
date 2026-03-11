require "test_helper"

class MediaEnvironmentServiceTest < ActiveSupport::TestCase
  setup do
    @user = users(:default_user)
    @extension1 = extensions(:extension1)
    @extension2 = extensions(:extension2)
    @sense1 = senses(:sense1)
  end

  test "temperature_balance calculates hot and cool durations" do
    @extension1.update!(temperature: "hot")
    @extension2.update!(temperature: "cool")

    now = Time.current
    activities = [
      Activity.new(user: @user, extension: @extension1, sense: @sense1, started_at: now - 1.hour, ended_at: now),
      Activity.new(user: @user, extension: @extension2, sense: @sense1, started_at: now - 30.minutes, ended_at: now)
    ]

    service = MediaEnvironmentService.new(activities: activities, extensions: [ @extension1, @extension2 ])
    balance = service.temperature_balance

    assert_equal 3600, balance[:hot_duration]
    assert_equal 1800, balance[:cool_duration]
  end

  test "temperature_balance ignores unclassified extensions" do
    now = Time.current
    activities = [
      Activity.new(user: @user, extension: @extension1, sense: @sense1, started_at: now - 1.hour, ended_at: now)
    ]

    service = MediaEnvironmentService.new(activities: activities, extensions: [ @extension1 ])
    balance = service.temperature_balance

    assert_equal 0, balance[:hot_duration]
    assert_equal 0, balance[:cool_duration]
  end

  test "dominant_temperature returns hot when hot duration is higher" do
    @extension1.update!(temperature: "hot")

    now = Time.current
    activities = [
      Activity.new(user: @user, extension: @extension1, sense: @sense1, started_at: now - 1.hour, ended_at: now)
    ]

    service = MediaEnvironmentService.new(activities: activities, extensions: [ @extension1 ])
    assert_equal "hot", service.dominant_temperature
  end

  test "dominant_temperature returns nil when no classified activities" do
    now = Time.current
    activities = [
      Activity.new(user: @user, extension: @extension1, sense: @sense1, started_at: now - 1.hour, ended_at: now)
    ]

    service = MediaEnvironmentService.new(activities: activities, extensions: [ @extension1 ])
    assert_nil service.dominant_temperature
  end

  test "hot_percentage and cool_percentage are calculated correctly" do
    @extension1.update!(temperature: "hot")
    @extension2.update!(temperature: "cool")

    now = Time.current
    activities = [
      Activity.new(user: @user, extension: @extension1, sense: @sense1, started_at: now - 1.hour, ended_at: now),
      Activity.new(user: @user, extension: @extension2, sense: @sense1, started_at: now - 1.hour, ended_at: now)
    ]

    service = MediaEnvironmentService.new(activities: activities, extensions: [ @extension1, @extension2 ])
    assert_equal 50, service.hot_percentage
    assert_equal 50, service.cool_percentage
  end

  test "percentages are zero when no classified activities" do
    service = MediaEnvironmentService.new(activities: [], extensions: [])
    assert_equal 0, service.hot_percentage
    assert_equal 0, service.cool_percentage
  end

  test "environment_message returns nil when no activities" do
    service = MediaEnvironmentService.new(activities: [], extensions: [])
    assert_nil service.environment_message
  end

  test "environment_message suggests classification when no extensions are classified" do
    now = Time.current
    activities = [
      Activity.new(user: @user, extension: @extension1, sense: @sense1, started_at: now - 1.hour, ended_at: now)
    ]

    service = MediaEnvironmentService.new(activities: activities, extensions: [ @extension1 ])
    assert_includes service.environment_message, "Classify your extensions"
  end

  test "environment_message reflects hot dominance" do
    @extension1.update!(temperature: "hot")

    now = Time.current
    activities = [
      Activity.new(user: @user, extension: @extension1, sense: @sense1, started_at: now - 1.hour, ended_at: now)
    ]

    service = MediaEnvironmentService.new(activities: activities, extensions: [ @extension1 ])
    assert_includes service.environment_message, "hot"
  end

  test "sense_ratio_insight warns about dominant sense" do
    now = Time.current
    activity = Activity.create!(
      user: @user,
      extension: @extension1,
      sense: @sense1,
      started_at: now - 2.hours,
      ended_at: now
    )

    service = MediaEnvironmentService.new(activities: [ activity ], extensions: [ @extension1 ])
    insight = service.sense_ratio_insight

    # With a single sense at 100%, it should warn
    assert_not_nil insight
    assert_includes insight, "dominates"
  end

  test "tetrad_coverage tracks extension tetrad status" do
    @extension1.update!(enhances: "Focus")
    @extension2.update!(enhances: "Speed", obsolesces: "Patience", retrieves: "Craft", reverses: "Burnout")

    service = MediaEnvironmentService.new(activities: [], extensions: [ @extension1, @extension2 ])
    coverage = service.tetrad_coverage

    assert_equal 2, coverage[:started]
    assert_equal 1, coverage[:complete]
    assert_equal 2, coverage[:total]
  end

  test "has_insights? returns false when no activities" do
    service = MediaEnvironmentService.new(activities: [], extensions: [])
    assert_not service.has_insights?
  end
end
