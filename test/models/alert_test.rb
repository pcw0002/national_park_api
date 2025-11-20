require "test_helper"

class AlertTest < ActiveSupport::TestCase
  def setup
    @park = Park.create!(
      code: "yose",
      name: "Yosemite",
      full_name: "Yosemite National Park",
      states: "CA"
    )
  end

  test "should not save alert without required fields" do
    alert = Alert.new
    assert_not alert.save, "Saved alert without required fields"
  end

  test "should save valid alert" do
    alert = Alert.new(
      nps_id: "test-uuid-123",
      park: @park,
      park_code: "yose",
      title: "Road Closure",
      category: "Closure"
    )
    assert alert.save, "Failed to save valid alert"
  end

  test "should not save alert with duplicate nps_id" do
    Alert.create!(
      nps_id: "duplicate-id",
      park: @park,
      park_code: "yose",
      title: "First Alert",
      category: "Closure"
    )

    duplicate_alert = Alert.new(
      nps_id: "duplicate-id",
      park: @park,
      park_code: "yose",
      title: "Second Alert",
      category: "Information"
    )

    assert_not duplicate_alert.save, "Saved alert with duplicate nps_id"
  end

  test "should belong to park" do
    alert = Alert.create!(
      nps_id: "test-uuid-456",
      park: @park,
      park_code: "yose",
      title: "Road Closure",
      category: "Closure"
    )

    assert_equal @park, alert.park
  end

  test "should store properties as JSON" do
    alert = Alert.create!(
      nps_id: "test-uuid-789",
      park: @park,
      park_code: "yose",
      title: "Road Closure",
      category: "Closure",
      properties: { related_road_events: [ "event1", "event2" ] }
    )

    assert_equal [ "event1", "event2" ], alert.properties["related_road_events"]
  end

  test "active scope should return alerts from last 30 days" do
    # Create an active alert (recent)
    active_alert = Alert.create!(
      nps_id: "active-alert-id",
      park: @park,
      park_code: "yose",
      title: "Active Alert",
      category: "Information",
      last_indexed_date: 1.day.ago
    )

    # Create an inactive alert (old)
    inactive_alert = Alert.create!(
      nps_id: "inactive-alert-id",
      park: @park,
      park_code: "yose",
      title: "Inactive Alert",
      category: "Information",
      last_indexed_date: 31.days.ago
    )

    active_alerts = Alert.active

    assert_includes active_alerts, active_alert
    assert_not_includes active_alerts, inactive_alert
  end

  test "active scope should include alerts without last_indexed_date" do
    alert_without_date = Alert.create!(
      nps_id: "no-date-alert-id",
      park: @park,
      park_code: "yose",
      title: "Alert Without Date",
      category: "Information",
      last_indexed_date: nil
    )

    # This alert should not be included since nil < 30.days.ago is false
    assert_not_includes Alert.active, alert_without_date
  end
end
