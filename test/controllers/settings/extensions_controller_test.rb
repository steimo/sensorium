require "test_helper"

class Settings::ExtensionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:default_user)
    @extension = extensions(:extension1)
    login_as @user
  end

  test "should get index" do
    get settings_extensions_url
    assert_response :success
  end

  test "should create extension" do
    assert_difference("Extension.count") do
      post settings_extensions_url, params: { extension: { name: "Meditation", description: "Calming practice" } }
    end
    assert_redirected_to settings_extensions_url
  end

  test "should not create extension with blank name" do
    assert_no_difference("Extension.count") do
      post settings_extensions_url, params: { extension: { name: "" } }
    end
    assert_response :unprocessable_entity
  end

  test "should destroy extension" do
    assert_difference("Extension.count", -1) do
      delete settings_extension_url(@extension)
    end
    assert_redirected_to settings_extensions_url
  end
end
