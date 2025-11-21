require "test_helper"

module Api
  module V1
    class AlertsControllerTest < ActionDispatch::IntegrationTest
      setup do
        @yosemite = Park.create!(
          code: "yose",
          name: "Yosemite",
          full_name: "Yosemite National Park",
          states: "CA",
          designation: "National Park"
        )

        # Active alert (within 30 days)
        @active_alert = Alert.create!(
          park: @yosemite,
          park_code: @yosemite.code,
          nps_id: "ABC-123",
          title: "Trail Closure",
          category: "Park Closure",
          description: "Vernal Falls trail closed for repairs",
          last_indexed_date: 5.days.ago
        )

        # Another active alert
        @another_active = Alert.create!(
          park: @yosemite,
          park_code: @yosemite.code,
          nps_id: "DEF-456",
          title: "Road Construction",
          category: "Caution",
          description: "Construction on Tioga Road",
          last_indexed_date: 10.days.ago
        )

        # Inactive alert (older than 30 days)
        @inactive_alert = Alert.create!(
          park: @yosemite,
          park_code: @yosemite.code,
          nps_id: "GHI-789",
          title: "Old Alert",
          category: "Information",
          description: "Old information",
          last_indexed_date: 45.days.ago
        )
      end

      test "should get active alerts for park" do
        get api_v1_park_alerts_url(@yosemite.code)
        assert_response :success

        json = JSON.parse(response.body)
        assert_equal 2, json["data"].length
        assert_equal "yose", json["meta"]["park_code"]
        assert_equal "Yosemite", json["meta"]["park_name"]
        assert_equal 2, json["meta"]["total_active_alerts"]
      end

      test "should only return active alerts (last 30 days)" do
        get api_v1_park_alerts_url(@yosemite.code)
        assert_response :success

        json = JSON.parse(response.body)
        alert_ids = json["data"].map { |a| a["id"] }

        assert_includes alert_ids, @active_alert.id
        assert_includes alert_ids, @another_active.id
        assert_not_includes alert_ids, @inactive_alert.id
      end

      test "should order alerts by last_indexed_date descending" do
        get api_v1_park_alerts_url(@yosemite.code)
        assert_response :success

        json = JSON.parse(response.body)
        dates = json["data"].map { |a| DateTime.parse(a["last_indexed_date"]) }

        assert_equal dates.sort.reverse, dates
      end

      test "should return 404 for invalid park code" do
        get api_v1_park_alerts_url("invalid")
        assert_response :not_found

        json = JSON.parse(response.body)
        assert json["error"].present?
      end

      test "should not include created_at and updated_at in response" do
        get api_v1_park_alerts_url(@yosemite.code)
        assert_response :success

        json = JSON.parse(response.body)
        assert_nil json["data"].first["created_at"]
        assert_nil json["data"].first["updated_at"]
      end

      test "should return empty array when park has no active alerts" do
        park_without_alerts = Park.create!(
          code: "test",
          name: "Test Park",
          full_name: "Test Park",
          states: "TX"
        )

        get api_v1_park_alerts_url(park_without_alerts.code)
        assert_response :success

        json = JSON.parse(response.body)
        assert_equal 0, json["data"].length
        assert_equal 0, json["meta"]["total_active_alerts"]
      end
    end
  end
end
