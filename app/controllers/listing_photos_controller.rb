class ListingPhotosController < ApplicationController
  before_action :authenticate_user!

  def destroy
    listing = Listing.find(params[:listing_id])
    authorize! :update, listing
    photo = listing.photos.find(params[:id])
    photo.destroy!

    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove(photo) }
      format.html { redirect_to edit_listing_path(listing), notice: "Photo removed.", status: :see_other }
    end
  end
end
