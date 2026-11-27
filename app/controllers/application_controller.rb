class ApplicationController < ActionController::Base
  include Pagy::Backend

  allow_browser versions: :modern

  before_action :configure_permitted_parameters, if: :devise_controller?

  rescue_from CanCan::AccessDenied, with: :access_denied

  helper_method :favorite_ids

  private

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: %i[name phone role dealership_name city])
    devise_parameter_sanitizer.permit(:account_update, keys: %i[name phone dealership_name city])
  end

  # Listing ids the current user saved — one query per request instead of one per card.
  def favorite_ids
    @favorite_ids ||= user_signed_in? ? current_user.favorites.pluck(:listing_id).to_set : Set.new
  end

  def access_denied(exception)
    respond_to do |format|
      format.json { render json: { error: "forbidden" }, status: :forbidden }
      format.any do
        if user_signed_in?
          redirect_back_or_to root_path, alert: exception.message
        else
          store_location_for(:user, request.fullpath) if request.get?
          redirect_to new_user_session_path, alert: "Please sign in to continue."
        end
      end
    end
  end
end
