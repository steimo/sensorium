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
      assert activity.occurred_on >= Date.today
      assert activity.occurred_on <= Date.today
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

  test "non-primary impact senses receive partial duration credit" do
    user = users(:default_user)
    sense_primary = senses(:sense1)
    sense_secondary = senses(:sense2)
    extension = extensions(:extension1)

    # extension1 has sense1 as primary and sense2 as non-primary (see fixtures)
    activity = user.activities.create!(
      extension: extension,
      sense: sense_primary,
      duration: 1000,
      occurred_on: Date.today
    )

    service = DashboardService.new(user)
    durations = service.sense_durations

    assert_equal 1000, durations[sense_primary.id]
    assert_equal 500, durations[sense_secondary.id]
  ensure
    activity&.destroy
  end

  test "primary impact weight is higher than non-primary impact weight" do
    user = users(:default_user)
    sense_primary = senses(:sense1)
    sense_secondary = senses(:sense2)
    extension = extensions(:extension1)

    activity = user.activities.create!(
      extension: extension,
      sense: sense_primary,
      duration: 1000,
      occurred_on: Date.today
    )

    service = DashboardService.new(user)
    durations = service.sense_durations

    assert durations[sense_primary.id] > durations[sense_secondary.id],
      "Primary sense duration (#{durations[sense_primary.id]}) should be greater than non-primary sense duration (#{durations[sense_secondary.id]})"
  ensure
    activity&.destroy
  end

  test "non-primary weight constant is 0.5" do
    assert_equal 0.5, DashboardService::NON_PRIMARY_WEIGHT
  end
end
