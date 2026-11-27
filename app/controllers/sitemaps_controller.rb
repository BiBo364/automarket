class SitemapsController < ApplicationController
  def show
    @listings = Listing.published.select(:id, :slug, :updated_at).order(updated_at: :desc).limit(50_000)
    @makes = Make.alphabetical.select(:slug)
    expires_in 1.hour, public: true
  end

  def robots
    expires_in 1.day, public: true
  end
end
