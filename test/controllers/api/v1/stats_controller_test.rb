require "test_helper"

module Api
  module V1
    class StatsControllerTest < ActionDispatch::IntegrationTest
      setup do
        # Create parks in different states
        @yosemite = Park.create!(
          code: "yose",
          name: "Yosemite",
          full_name: "Yosemite National Park",
          states: "CA",
          designation: "National Park",
          latitude: "37.8",
          longitude: "-119.5",
          description: "Beautiful park"
        )

        @grand_canyon = Park.create!(
          code: "grca",
          name: "Grand Canyon",
          full_name: "Grand Canyon National Park",
          states: "AZ",
          designation: "National Park",
          latitude: "36.0",
          longitude: "-112.1",
          description: "Amazing canyon"
        )

        @golden_gate = Park.create!(
          code: "goga",
          name: "Golden Gate",
          full_name: "Golden Gate NRA",
          states: "CA",
          designation: "National Recreation Area",
          latitude: "37.8",
          longitude: "-122.4",
          description: "Urban park"
        )

        # Multi-state park
        @yellowstone = Park.create!(
          code: "yell",
          name: "Yellowstone",
          full_name: "Yellowstone National Park",
          states: "WY,MT,ID",
          designation: "National Park"
        )

        # Park without coordinates or description
        @sparse_park = Park.create!(
          code: "test",
          name: "Test",
          full_name: "Test Park",
          states: "TX",
          designation: "National Monument",
          latitude: nil,
          longitude: nil,
          description: nil
        )

        # Create alerts
        # Active alerts
        @yosemite_alert1 = Alert.create!(
          park: @yosemite,
          park_code: @yosemite.code,
          nps_id: "ABC-1",
          title: "Closure",
          category: "Park Closure",
          last_indexed_date: 5.days.ago
        )

        @yosemite_alert2 = Alert.create!(
          park: @yosemite,
          park_code: @yosemite.code,
          nps_id: "ABC-2",
          title: "Info",
          category: "Information",
          last_indexed_date: 10.days.ago
        )

        @grand_canyon_alert = Alert.create!(
          park: @grand_canyon,
          park_code: @grand_canyon.code,
          nps_id: "GC-1",
          title: "Caution",
          category: "Caution",
          last_indexed_date: 3.days.ago
        )

        # Inactive alert (older than 30 days)
        @old_alert = Alert.create!(
          park: @grand_canyon,
          park_code: @grand_canyon.code,
          nps_id: "GC-2",
          title: "Old",
          category: "Information",
          last_indexed_date: 45.days.ago
        )
      end

      # Quick Stats Tests
      test "should get quick stats" do
        get api_v1_stats_url
        assert_response :success

        json = JSON.parse(response.body)
        assert json["data"].present?
        assert json["meta"].present?
        assert json["meta"]["generated_at"].present?
      end

      test "quick stats should have overview section" do
        get api_v1_stats_url
        json = JSON.parse(response.body)

        overview = json["data"]["overview"]
        assert_equal 5, overview["total_parks"]
        assert_equal 4, overview["total_alerts"]
        assert_equal 3, overview["active_alerts"]
        assert_equal 2, overview["parks_with_active_alerts"]
      end

      test "quick stats should have top_states limited to 5" do
        get api_v1_stats_url
        json = JSON.parse(response.body)

        top_states = json["data"]["top_states"]
        assert top_states.length <= 5
        assert top_states.first.key?("state")
        assert top_states.first.key?("count")
      end

      test "quick stats should count multi-state parks correctly" do
        get api_v1_stats_url
        json = JSON.parse(response.body)

        top_states = json["data"]["top_states"]
        state_counts = top_states.to_h { |s| [ s["state"], s["count"] ] }

        # CA should have 2 parks (Yosemite and Golden Gate)
        assert_equal 2, state_counts["CA"]
        # At least one park should be counted
        assert state_counts.values.any? { |count| count >= 1 }
      end

      test "quick stats should have alert_categories limited to 5" do
        get api_v1_stats_url
        json = JSON.parse(response.body)

        categories = json["data"]["alert_categories"]
        assert categories.length <= 5
        assert categories.first.key?("category")
        assert categories.first.key?("count")
      end

      test "quick stats should only count active alerts in categories" do
        get api_v1_stats_url
        json = JSON.parse(response.body)

        categories = json["data"]["alert_categories"]
        total_count = categories.sum { |c| c["count"] }

        assert_equal 3, total_count # Only 3 active alerts
      end

      # Detailed Stats Tests
      test "should get detailed stats" do
        get api_v1_stats_detailed_url
        assert_response :success

        json = JSON.parse(response.body)
        assert json["data"].present?
        assert json["meta"].present?
        assert json["meta"]["computation_time_ms"].present?
      end

      test "detailed stats should have extended overview" do
        get api_v1_stats_detailed_url
        json = JSON.parse(response.body)

        overview = json["data"]["overview"]
        assert_equal 5, overview["total_parks"]
        assert_equal 4, overview["total_alerts"]
        assert_equal 3, overview["active_alerts"]
        assert_equal 1, overview["inactive_alerts"]
        assert_equal 2, overview["parks_with_active_alerts"]
        assert_equal 3, overview["parks_without_alerts"]
      end

      test "detailed stats should have geography section" do
        get api_v1_stats_detailed_url
        json = JSON.parse(response.body)

        geography = json["data"]["geography"]
        assert geography["parks_by_state"].present?
        assert geography["parks_by_state"].length <= 15
        assert_equal 1, geography["multi_state_parks"]
      end

      test "detailed stats should have alerts section" do
        get api_v1_stats_detailed_url
        json = JSON.parse(response.body)

        alerts = json["data"]["alerts"]
        assert alerts["by_category"].present?
        assert alerts["most_alerted_parks"].present?
        assert alerts["recent_activity"].present?
      end

      test "detailed stats most_alerted_parks should be ordered correctly" do
        get api_v1_stats_detailed_url
        json = JSON.parse(response.body)

        parks = json["data"]["alerts"]["most_alerted_parks"]
        assert parks.length <= 10

        # Yosemite should be first with 2 active alerts
        assert_equal "yose", parks.first["park_code"]
        assert_equal 2, parks.first["active_alerts"]
      end

      test "detailed stats should have parks section" do
        get api_v1_stats_detailed_url
        json = JSON.parse(response.body)

        parks = json["data"]["parks"]
        assert parks["by_designation"].present?
        assert parks["data_coverage"].present?
      end

      test "detailed stats data_coverage should track coordinates" do
        get api_v1_stats_detailed_url
        json = JSON.parse(response.body)

        coverage = json["data"]["parks"]["data_coverage"]
        assert_equal 3, coverage["with_coordinates"] # yellowstone and sparse_park have nil coordinates
        assert_equal 3, coverage["with_description"] # yellowstone and sparse_park have nil description
        assert_equal 0, coverage["with_established_date"] # None have this
      end

      test "detailed stats should track computation time" do
        get api_v1_stats_detailed_url
        json = JSON.parse(response.body)

        computation_time = json["meta"]["computation_time_ms"]
        assert computation_time.is_a?(Numeric)
        assert computation_time >= 0
      end

      test "detailed stats parks_by_designation should be sorted by count" do
        get api_v1_stats_detailed_url
        json = JSON.parse(response.body)

        designations = json["data"]["parks"]["by_designation"]
        counts = designations.map { |d| d["count"] }

        assert_equal counts.sort.reverse, counts
      end

      test "detailed stats recent_activity should track time windows" do
        get api_v1_stats_detailed_url
        json = JSON.parse(response.body)

        activity = json["data"]["alerts"]["recent_activity"]
        assert activity["alerts_last_7_days"].present?
        assert activity["alerts_last_30_days"].present?
        assert activity["alerts_last_7_days"] <= activity["alerts_last_30_days"]
      end
    end
  end
end
