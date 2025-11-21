module Api
  module V1
    class StatsController < ApplicationController
      # Configuration constants for result limits
      # Keeping these small for API response size and performance
      TOP_STATES_QUICK = 5
      TOP_STATES_DETAILED = 15
      TOP_ALERT_CATEGORIES = 5
      TOP_ALERTED_PARKS = 10

      # GET /api/v1/stats
      # Designed for dashboard displays where speed matters.
      # Runs ~2-3 queries and returns only the most important metrics.
      def index
        render json: {
          data: quick_stats,
          meta: {
            generated_at: Time.current.iso8601
          }
        }
      end

      # GET /api/v1/stats/detailed
      # More resource-intensive than quick stats. Computation time is tracked
      # to help monitor performance as the dataset grows.
      def detailed
        start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)

        stats = detailed_stats

        end_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)
        computation_time = ((end_time - start_time) * 1000).round(2)

        render json: {
          data: stats,
          meta: {
            generated_at: Time.current.iso8601,
            computation_time_ms: computation_time
          }
        }
      end

      private

      def quick_stats
        {
          overview: quick_overview,
          top_states: top_states_by_park_count(TOP_STATES_QUICK),
          alert_categories: top_alert_categories
        }
      end

      def detailed_stats
        {
          overview: overview_stats,
          geography: geography_stats,
          alerts: alert_stats,
          parks: park_stats
        }
      end

      def quick_overview
        {
          total_parks: Park.count,
          total_alerts: Alert.count,
          active_alerts: Alert.active.count,
          parks_with_active_alerts: parks_with_active_alerts_count
        }
      end

      def overview_stats
        active_alert_count = Alert.active.count
        total_alerts = Alert.count

        {
          total_parks: Park.count,
          total_alerts: total_alerts,
          active_alerts: active_alert_count,
          inactive_alerts: total_alerts - active_alert_count,
          parks_with_active_alerts: parks_with_active_alerts_count,
          parks_without_alerts: parks_without_alerts_count
        }
      end

      # Note: Some parks span multiple states (e.g., Yellowstone: "WY,MT,ID")
      # so we parse comma-separated values and count each state separately
      def geography_stats
        state_counts, multi_state_count = calculate_state_distribution

        {
          parks_by_state: state_counts
            .sort_by { |_, count| -count }
            .first(TOP_STATES_DETAILED)
            .map { |state, count| { state: state, count: count } },
          multi_state_parks: multi_state_count
        }
      end

      def alert_stats
        {
          by_category: active_alerts_by_category,
          most_alerted_parks: most_alerted_parks,
          recent_activity: recent_alert_activity
        }
      end

      def park_stats
        {
          by_designation: parks_by_designation,
          data_coverage: data_coverage_metrics
        }
      end

      # Uses merge(Alert.active) to leverage the existing scope definition
      def parks_with_active_alerts_count
        Park.joins(:alerts).merge(Alert.active).distinct.count
      end

      def parks_without_alerts_count
        Park.left_joins(:alerts).where(alerts: { id: nil }).count
      end

      # Returns [state_counts_hash, multi_state_park_count]
      def calculate_state_distribution
        state_counts = Hash.new(0)
        multi_state_count = 0

        Park.pluck(:states).each do |states_string|
          next if states_string.blank?

          states = states_string.split(",").map(&:strip)
          multi_state_count += 1 if states.length > 1

          states.each { |state| state_counts[state] += 1 }
        end

        [ state_counts, multi_state_count ]
      end

      # Used for both quick and detailed stats
      def top_states_by_park_count(limit)
        state_counts, _ = calculate_state_distribution

        state_counts
          .sort_by { |_, count| -count }
          .first(limit)
          .map { |state, count| { state:, count: } }
      end

      def top_alert_categories
        Alert.active
          .group(:category)
          .count
          .sort_by { |_, count| -count }
          .first(TOP_ALERT_CATEGORIES)
          .map { |category, count| { category:, count: } }
      end

      def active_alerts_by_category
        Alert.active
          .group(:category)
          .count
          .sort_by { |_, count| -count }
          .map { |category, count| { category:, count: } }
      end

      # Parks with the most active alerts
      def most_alerted_parks
        Park.joins(:alerts)
          .merge(Alert.active)
          .select("parks.code, parks.name, COUNT(alerts.id) as alerts_count")
          .group("parks.id, parks.code, parks.name")
          .order("alerts_count DESC")
          .limit(TOP_ALERTED_PARKS)
          .map { |park|
            {
              park_code: park.code,
              park_name: park.name,
              active_alerts: park.alerts_count
            }
          }
      end

      # Note: Uses custom date ranges, not the Alert.active scope,
      # to show trending data beyond just "active" alerts
      def recent_alert_activity
        {
          alerts_last_7_days: Alert.where("last_indexed_date >= ?", 7.days.ago).count,
          alerts_last_30_days: Alert.where("last_indexed_date >= ?", 30.days.ago).count
        }
      end

      def parks_by_designation
        Park.where.not(designation: [ nil, "" ])
          .group(:designation)
          .count
          .sort_by { |_, count| -count }
          .map { |designation, count| { designation:, count: } }
      end

      def data_coverage_metrics
        {
          with_coordinates: Park.where.not(latitude: nil, longitude: nil).count,
          with_description: Park.where.not(description: [ nil, "" ]).count,
          with_established_date: Park.where.not(established_date: nil).count
        }
      end
    end
  end
end
