require "test_helper"

class SensesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @sense = senses(:sense1)
    @user = users(:default_user)
    login_as @user
  end

  test "should get index" do
    skip("later")
    get senses_url
    assert_response :success
  end

  test "should get new" do
    get new_sense_url
    assert_response :success
  end

  test "should create sense" do
    skip("later")
    assert_difference("Sense.count") do
      post senses_url, params: { sense: {} }
    end

    assert_redirected_to sense_url(Sense.last)
  end

  test "should show sense" do
    skip("Return later")
    get sense_url(@sense)
    assert_response :success
  end

  test "should get edit" do
    get edit_sense_url(@sense)
    assert_response :success
  end

  test "should update sense" do
    patch sense_url(@sense), params: { sense: {} }
    assert_redirected_to sense_url(@sense)
  end

  test "should destroy sense" do
    assert_difference("Sense.count", -1) do
      delete sense_url(@sense)
    end

    assert_redirected_to senses_url
  end
end
