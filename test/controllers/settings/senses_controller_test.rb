require "test_helper"

class Settings::SensesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:default_user)
    @sense = senses(:sense1)
    login_as @user
  end

  test "should get index" do
    get settings_senses_url
    assert_response :success
  end

  test "should create sense" do
    assert_difference("Sense.count") do
      post settings_senses_url, params: { sense: { name: "Proprioception", description: "Body position", color: "#ff0000" } }
    end
    assert_redirected_to settings_senses_url
  end

  test "should not create sense with blank name" do
    assert_no_difference("Sense.count") do
      post settings_senses_url, params: { sense: { name: "" } }
    end
    assert_response :unprocessable_entity
  end

  test "should get edit" do
    get edit_settings_sense_url(@sense)
    assert_response :success
  end

  test "should update sense" do
    patch settings_sense_url(@sense), params: { sense: { name: "Updated Sense", color: "#ff0000" } }
    assert_redirected_to settings_senses_url
    assert_equal "Updated Sense", @sense.reload.name
  end

  test "should not update sense with blank name" do
    patch settings_sense_url(@sense), params: { sense: { name: "" } }
    assert_response :unprocessable_entity
  end

  test "should destroy sense" do
    assert_difference("Sense.count", -1) do
      delete settings_sense_url(@sense)
    end
    assert_redirected_to settings_senses_url
  end
end
