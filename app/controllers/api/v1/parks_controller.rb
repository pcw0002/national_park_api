module Api
  module V1
    class ParksController < ApplicationController
      def index
        parks = Park.all

        if params[:state].present?
          state_code = params[:state].upcase
          parks = parks.where("states LIKE ?", "%#{state_code}%")
        end

        # Order by name
        parks = parks.order(:name)

        # Paginate
        @pagy, @parks = pagy(:offset, parks, limit: 20)

        render json: {
          data: @parks.as_json(except: [ :created_at, :updated_at ]),
          pagy: @pagy.data_hash
        }
      end

      # GET /api/v1/parks/:code
      # Return a single park by its unique code
      def show
        @park = Park.find_by!(code: params[:code])

        render json: {
          data: @park.as_json(except: [ :created_at, :updated_at ])
        }
      rescue ActiveRecord::RecordNotFound
        render json: {
          error: "Park not found",
          code: params[:code]
        }, status: :not_found
      end

      private
    end
  end
end
