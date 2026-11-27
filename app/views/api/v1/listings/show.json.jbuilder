json.data do
  json.partial! "api/v1/listings/listing", listing: @listing
  json.description @listing.description
  json.color @listing.color
  json.latitude @listing.latitude&.to_f
  json.longitude @listing.longitude&.to_f
  json.photos @listing.photos.map { |photo| photo.image.url }
  json.seller @listing.user.display_name
end
