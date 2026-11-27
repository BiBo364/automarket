# Looks up latitude/longitude for a listing address (OpenStreetMap Nominatim) outside the web request.
class GeocodeListingJob < ApplicationJob
  queue_as :default
  retry_on Geocoder::Error, Timeout::Error, wait: :polynomially_longer, attempts: 5
  discard_on ActiveRecord::RecordNotFound

  def perform(listing_id)
    listing = Listing.find(listing_id)
    coordinates = Geocoder.coordinates(listing.full_address)
    # Fall back to the city centre when the street address is unknown to the geocoder.
    coordinates ||= Listing::CITIES[listing.city]
    return if coordinates.blank?

    listing.update_columns(latitude: coordinates[0], longitude: coordinates[1], updated_at: Time.current)
  end
end
