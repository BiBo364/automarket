module Admin
  # Moderation: every listing in any status, with quick status changes.
  class ListingsController < BaseController
    def index
      scope = Listing.includes(:user, car_model: :make).order(created_at: :desc)
      scope = scope.where(status: params[:status]) if Listing.statuses.key?(params[:status])
      scope = scope.where("listings.title LIKE ?", "%#{Listing.sanitize_sql_like(params[:q].strip)}%") if params[:q].present?
      @pagy, @listings = pagy(scope, limit: 20)
    end

    def update
      listing = Listing.find(params[:id])
      if listing.update(params.expect(listing: [ :status ]))
        redirect_to admin_listings_path(request.query_parameters), notice: "“#{listing.title}” is now #{listing.status}."
      else
        redirect_to admin_listings_path, alert: listing.errors.full_messages.to_sentence
      end
    end

    def destroy
      listing = Listing.find(params[:id])
      listing.destroy!
      redirect_to admin_listings_path, notice: "Listing deleted.", status: :see_other
    end
  end
end
