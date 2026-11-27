class HomeController < ApplicationController
  def index
    @search = ListingSearch.new
    @featured = Listing.featured.for_cards.order(featured_until: :desc).limit(6)
    @latest = Listing.published.for_cards.order(published_at: :desc).limit(8)
    # Popular makes with live listing counts — one GROUP BY query over makes ⋈ car_models ⋈ listings.
    @makes = Make.joins(car_models: :listings)
                 .merge(Listing.published)
                 .group("makes.id")
                 .select("makes.*, COUNT(listings.id) AS listings_count")
                 .order("listings_count DESC, makes.name")
                 .limit(12)
  end
end
