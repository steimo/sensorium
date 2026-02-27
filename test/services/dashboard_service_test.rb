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

  test "gets activities for today by default" do
    activities = @service.activities
    assert_not_nil activities
    activities.each do |activity|
      assert activity.occurred_on >= Date.today
      assert activity.occurred_on <= Date.today
    end
  end

  test "gets user extensions with impacts" do
    extensions = @service.extensions
    assert_not_nil extensions
  end

  test "defaults to today when no date is provided" do
    service = DashboardService.new(@user)
    assert_equal Date.today, service.start_date
    assert_equal Date.today, service.end_date
  end

  test "calculates correct date range for a specific date" do
    specific_date = Date.new(2024, 1, 15)
    service = DashboardService.new(@user, date: specific_date)
    assert_equal specific_date, service.start_date
    assert_equal specific_date, service.end_date
  end
end
