class FavoritesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_listing, only: %i[create destroy]

  def index
    scope = current_user.favorite_listings.for_cards.order("favorites.created_at DESC")
    @pagy, @listings = pagy(scope)
  end

  def create
    favorite = current_user.favorites.build(listing: @listing)
    authorize! :create, favorite
    favorite.save! unless favorite_ids.include?(@listing.id)
    favorite_ids << @listing.id
    respond
  end

  def destroy
    favorite = current_user.favorites.find_by(listing: @listing)
    if favorite
      authorize! :destroy, favorite
      favorite.destroy!
    end
    favorite_ids.delete(@listing.id)
    respond
  end

  private

  def set_listing
    @listing = Listing.accessible_by(current_ability).find(params[:listing_id])
  end

  def respond
    @listing.reload
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(helpers.dom_id(@listing, :favorite),
                                                  partial: "favorites/button", locals: { listing: @listing })
      end
      format.html { redirect_back_or_to @listing, status: :see_other }
    end
  end
end
