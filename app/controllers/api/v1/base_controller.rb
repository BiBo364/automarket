module Api
  module V1
    # Public read-only JSON API (used by the React quick search and the make → model dropdown).
    class BaseController < ActionController::API
      include Pagy::Backend
      include ActionController::Caching

      rescue_from ActiveRecord::RecordNotFound do
        render json: { error: "not_found" }, status: :not_found
      end
      rescue_from ActionController::ParameterMissing do |e|
        render json: { error: "bad_request", message: e.message }, status: :bad_request
      end
    end
  end
end
