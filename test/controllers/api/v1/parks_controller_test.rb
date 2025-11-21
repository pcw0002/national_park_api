require "test_helper"

module Api
  module V1
    class ParksControllerTest < ActionDispatch::IntegrationTest
      setup do
        # Create test parks
        @yosemite = Park.create!(
          code: "yose",
          name: "Yosemite",
          full_name: "Yosemite National Park",
          states: "CA",
          designation: "National Park",
          latitude: "37.848833",
          longitude: "-119.557187",
          description: "Not just a great valley, but a shrine to human foresight."
        )

        @grand_canyon = Park.create!(
          code: "grca",
          name: "Grand Canyon",
          full_name: "Grand Canyon National Park",
          states: "AZ",
          designation: "National Park",
          latitude: "36.056595",
          longitude: "-112.125092",
          description: "Grand Canyon National Park is a World Heritage Site."
        )

        @golden_gate = Park.create!(
          code: "goga",
          name: "Golden Gate",
          full_name: "Golden Gate National Recreation Area",
          states: "CA",
          designation: "National Recreation Area",
          latitude: "37.855765",
          longitude: "-122.475525",
          description: "Golden Gate National Recreation Area is one of the largest urban parks."
        )
      end

      test "should get index with all parks" do
        get api_v1_parks_url
        assert_response :success

        json = JSON.parse(response.body)
        assert_equal 3, json["data"].length
        assert json["pagy"].present?
      end

      test "should filter parks by state" do
        get api_v1_parks_url, params: { state: "CA" }
        assert_response :success

        json = JSON.parse(response.body)
        assert_equal 2, json["data"].length
        assert json["data"].all? { |park| park["states"].include?("CA") }
      end

      test "should return parks ordered by name" do
        get api_v1_parks_url
        assert_response :success

        json = JSON.parse(response.body)
        names = json["data"].map { |park| park["name"] }
        assert_equal names.sort, names
      end

      test "should get specific park by code" do
        get api_v1_park_url(@yosemite.code)
        assert_response :success

        json = JSON.parse(response.body)
        assert_equal "yose", json["data"]["code"]
        assert_equal "Yosemite", json["data"]["name"]
      end

      test "should return 404 for invalid park code" do
        get api_v1_park_url("invalid")
        assert_response :not_found

        json = JSON.parse(response.body)
        assert json["error"].present?
      end

      test "should not include created_at and updated_at in response" do
        get api_v1_park_url(@yosemite.code)
        assert_response :success

        json = JSON.parse(response.body)
        assert_nil json["data"]["created_at"]
        assert_nil json["data"]["updated_at"]
      end
    end
  end
end
