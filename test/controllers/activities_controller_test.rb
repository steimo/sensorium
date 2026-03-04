require "test_helper"

class ActivitiesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:default_user)
    @activity = activities(:reading)
    @extension = extensions(:extension1)
    @sense = senses(:sense1)
    login_as @user
  end

  test "should get index" do
    get activities_url
    assert_response :success
  end

  test "should get new" do
    get new_activity_url
    assert_response :success
  end

  test "should show only extensions impacting the given sense" do
    get new_activity_url(sense_id: @sense.id)
    assert_response :success
    assert_select "option", text: @extension.name
  end

  test "should not show extensions that do not impact the given sense" do
    other_sense = senses(:sense2)
    get new_activity_url(sense_id: other_sense.id)
    assert_response :success
    assert_select "option", text: @extension.name, count: 0
  end

  test "should show sense-filtered extensions when editing activity" do
    get edit_activity_url(@activity)
    assert_response :success
    assert_select "option", text: @extension.name
  end

  test "should create new activity" do
    now = Time.current
    assert_difference("Activity.count") do
      post activities_url, params: {
        extension_id: @extension.id,
        sense_id: @sense.id,
        started_at: (now - 15.minutes).iso8601,
        ended_at: now.iso8601
      }
    end

    assert_redirected_to dashboard_path
    assert_match /Added time!/, flash[:notice]
  end

  test "should create new activity even when one already exists for the same day" do
    Activity.create!(
      user: @user,
      extension: @extension,
      sense: @sense,
      started_at: 30.minutes.ago,
      ended_at: Time.current
    )

    now = Time.current
    assert_difference("Activity.count") do
      post activities_url, params: {
        extension_id: @extension.id,
        sense_id: @sense.id,
        started_at: (now - 15.minutes).iso8601,
        ended_at: now.iso8601
      }
    end

    assert_redirected_to dashboard_path
    assert_match /Added time!/, flash[:notice]
  end

  test "should handle invalid extension_id" do
    now = Time.current
    post activities_url, params: {
      extension_id: 99999,
      sense_id: @sense.id,
      started_at: (now - 15.minutes).iso8601,
      ended_at: now.iso8601
    }
    assert_redirected_to dashboard_path
  end

  test "should handle invalid sense_id" do
    now = Time.current
    post activities_url, params: {
      extension_id: @extension.id,
      sense_id: 99999,
      started_at: (now - 15.minutes).iso8601,
      ended_at: now.iso8601
    }
    assert_redirected_to dashboard_path
  end

  test "should handle invalid timestamps in quick add" do
    assert_no_difference("Activity.count") do
      post activities_url, params: {
        extension_id: @extension.id,
        sense_id: @sense.id,
        started_at: "not-a-date",
        ended_at: "also-not-a-date"
      }
    end
    assert_redirected_to dashboard_path
  end

  test "should handle reversed timestamps in quick add" do
    now = Time.current
    assert_no_difference("Activity.count") do
      post activities_url, params: {
        extension_id: @extension.id,
        sense_id: @sense.id,
        started_at: now.iso8601,
        ended_at: (now - 15.minutes).iso8601
      }
    end
    assert_redirected_to dashboard_path
  end

  test "should handle validation errors" do
    post activities_url, params: {
      activity: {
        extension_id: @extension.id,
        sense_id: @sense.id,
        started_at: Time.current,
        ended_at: 1.hour.ago
      }
    }

    assert_response :unprocessable_entity
  end

  test "should show extension error when no extension selected" do
    post activities_url, params: {
      activity: {
        sense_id: @sense.id,
        started_at: Time.current
      }
    }

    assert_response :unprocessable_entity
    assert_select "p", text: /must exist/
  end

  test "should show activity" do
    get activity_url(@activity)
    assert_response :success
  end

  test "should get edit" do
    get edit_activity_url(@activity)
    assert_response :success
  end

  test "should update activity" do
    patch activity_url(@activity), params: {
      activity: { started_at: "2024-05-15T10:00", ended_at: "2024-05-15T12:00" }
    }
    assert_redirected_to dashboard_path
  end

  test "should not update activity with invalid params" do
    patch activity_url(@activity), params: {
      activity: { started_at: "2024-05-15T12:00", ended_at: "2024-05-15T10:00" }
    }
    assert_response :unprocessable_entity
  end

  test "should destroy activity" do
    assert_difference("Activity.count", -1) do
      delete activity_url(@activity)
    end

    assert_redirected_to activities_url
    assert_match /successfully destroyed/, flash[:notice]
  end

  test "should redirect to dashboard after destroying activity from dashboard" do
    assert_difference("Activity.count", -1) do
      delete activity_url(@activity), headers: { "HTTP_REFERER" => dashboard_url }
    end

    assert_redirected_to dashboard_url
    assert_match /successfully destroyed/, flash[:notice]
  end
end
