module Api
  module V1
    class AlertsController < ApplicationController
      def index
        @park = Park.find_by!(code: params[:park_code])

        @alerts = @park.alerts.active.order(last_indexed_date: :desc)

        render json: {
          # No need to return created_at and updated_at since last_indexed_date is the source of truth
          data: @alerts.as_json(except: [ :created_at, :updated_at ]),
          meta: {
            park_code: @park.code,
            park_name: @park.name,
            total_active_alerts: @alerts.count
          }
        }
      rescue ActiveRecord::RecordNotFound
        render json: {
          error: "Park not found",
          code: params[:park_code]
        }, status: :not_found
      end
    end
  end
end
