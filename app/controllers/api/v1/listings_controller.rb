module Api
  module V1
    class ListingsController < BaseController
      MAX_LIMIT = 50

      # GET /api/v1/listings?q=vios&make=toyota&min_price=300000000&sort=price_asc&page=2&limit=12
      def index
        @search = ListingSearch.new(params.permit(ListingSearch.attribute_names))
        limit = params.fetch(:limit, Pagy::DEFAULT[:limit]).to_i.clamp(1, MAX_LIMIT)
        @pagy, @listings = pagy(@search.results.with_catalog, limit: limit)
      end

      def show
        @listing = Listing.where(status: %w[published sold]).with_catalog.includes(:user).find(params[:id])
      end
    end
  end
end
