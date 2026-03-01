require "test_helper"

class Settings::ImpactsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:default_user)
    @extension = extensions(:extension1)
    @sense = senses(:sense2)
    @impact = impacts(:impact1)
    login_as @user
  end

  test "should create impact" do
    assert_difference("Impact.count") do
      post settings_impacts_url, params: { impact: { extension_id: @extension.id, sense_id: @sense.id } }
    end
    assert_redirected_to settings_extensions_url
  end

  test "should set first impact as primary automatically" do
    extension = extensions(:extension2)
    assert_difference("Impact.count") do
      post settings_impacts_url, params: { impact: { extension_id: extension.id, sense_id: @sense.id } }
    end
    assert Impact.last.primary?
  end

  test "should not set subsequent impact as primary automatically" do
    assert_difference("Impact.count") do
      post settings_impacts_url, params: { impact: { extension_id: @extension.id, sense_id: @sense.id } }
    end
    assert_not Impact.last.primary?
  end

  test "should update impact primary flag" do
    patch settings_impact_url(@impact), params: { impact: { primary: true } }
    assert_redirected_to settings_extensions_url
    assert @impact.reload.primary?
  end

  test "should destroy impact" do
    assert_difference("Impact.count", -1) do
      delete settings_impact_url(@impact)
    end
    assert_redirected_to settings_extensions_url
  end
end
