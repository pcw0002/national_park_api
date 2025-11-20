require "test_helper"

class ParkTest < ActiveSupport::TestCase
  test "should not save park without required fields" do
    park = Park.new
    assert_not park.save, "Saved park without required fields"
  end

  test "should save valid park" do
    park = Park.new(
      code: "yose",
      name: "Yosemite",
      full_name: "Yosemite National Park",
      states: "CA"
    )
    assert park.save, "Failed to save valid park"
  end

  test "should not save park with duplicate code" do
    park1 = Park.create!(
      code: "yose",
      name: "Yosemite",
      full_name: "Yosemite National Park",
      states: "CA"
    )

    park2 = Park.new(
      code: "yose",
      name: "Another Park",
      full_name: "Another Park Full Name",
      states: "CA"
    )

    assert_not park2.save, "Saved park with duplicate code"
  end

  test "should store properties as JSON" do
    park = Park.create!(
      code: "yose",
      name: "Yosemite",
      full_name: "Yosemite National Park",
      states: "CA",
      properties: { activities: [ "hiking", "camping" ], images: [ { url: "test.jpg" } ] }
    )

    assert_equal [ "hiking", "camping" ], park.properties["activities"]
    assert_equal [ { "url" => "test.jpg" } ], park.properties["images"]
  end

  test "should have many alerts" do
    park = Park.create!(
      code: "yose",
      name: "Yosemite",
      full_name: "Yosemite National Park",
      states: "CA"
    )

    alert = park.alerts.create!(
      nps_id: "test-alert-id",
      park_code: "yose",
      title: "Test Alert",
      category: "Information"
    )

    assert_equal 1, park.alerts.count
    assert_equal alert, park.alerts.first
  end

  test "should destroy associated alerts when park is destroyed" do
    park = Park.create!(
      code: "yose",
      name: "Yosemite",
      full_name: "Yosemite National Park",
      states: "CA"
    )

    park.alerts.create!(
      nps_id: "test-alert-destroy-id",
      park_code: "yose",
      title: "Test Alert",
      category: "Information"
    )

    assert_difference "Alert.count", -1 do
      park.destroy
    end
  end
end
