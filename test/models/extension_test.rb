require "test_helper"

class ExtensionTest < ActiveSupport::TestCase
  setup do
    @extension = extensions(:extension1)
  end

  test "valid temperature values are accepted" do
    @extension.temperature = "hot"
    assert @extension.valid?

    @extension.temperature = "cool"
    assert @extension.valid?
  end

  test "blank temperature is accepted" do
    @extension.temperature = ""
    assert @extension.valid?

    @extension.temperature = nil
    assert @extension.valid?
  end

  test "invalid temperature is rejected" do
    @extension.temperature = "warm"
    assert_not @extension.valid?
    assert_includes @extension.errors[:temperature], "is not included in the list"
  end

  test "hot? returns true when temperature is hot" do
    @extension.temperature = "hot"
    assert @extension.hot?
    assert_not @extension.cool?
  end

  test "cool? returns true when temperature is cool" do
    @extension.temperature = "cool"
    assert @extension.cool?
    assert_not @extension.hot?
  end

  test "tetrad_complete? returns true when all tetrad fields are filled" do
    @extension.enhances = "Focus"
    @extension.obsolesces = "Distraction"
    @extension.retrieves = "Deep thought"
    @extension.reverses = "Information overload"
    assert @extension.tetrad_complete?
  end

  test "tetrad_complete? returns false when any tetrad field is blank" do
    @extension.enhances = "Focus"
    @extension.obsolesces = "Distraction"
    @extension.retrieves = "Deep thought"
    @extension.reverses = nil
    assert_not @extension.tetrad_complete?
  end

  test "tetrad_started? returns true when any tetrad field has content" do
    @extension.enhances = "Focus"
    assert @extension.tetrad_started?
  end

  test "tetrad_started? returns false when no tetrad fields have content" do
    assert_not @extension.tetrad_started?
  end
end
