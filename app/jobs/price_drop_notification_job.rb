# Emails every user who saved the listing when its price goes down.
class PriceDropNotificationJob < ApplicationJob
  queue_as :mailers
  discard_on ActiveRecord::RecordNotFound

  def perform(listing_id, old_price, new_price)
    listing = Listing.find(listing_id)
    return unless listing.published? && listing.price == new_price # a newer change superseded this one

    listing.favorites.includes(:user).find_each do |favorite|
      next if favorite.user_id == listing.user_id

      ListingMailer.with(user: favorite.user, listing: listing, old_price: old_price, new_price: new_price)
                   .price_drop.deliver_later
    end
  end
end
