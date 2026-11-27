json.id listing.id
json.title listing.title
json.make listing.car_model.make.name
json.model listing.car_model.name
json.year listing.year
json.price listing.price
json.price_formatted ActiveSupport::NumberHelper.number_to_currency(listing.price, unit: "₫", delimiter: ".", precision: 0, format: "%n %u")
json.mileage_km listing.mileage_km
json.fuel_type listing.fuel_type
json.transmission listing.transmission
json.body_type listing.body_type
json.city listing.city
json.status listing.status
json.featured listing.featured?
json.image_url listing.cover_photo&.image&.url
json.distance_km listing.distance.to_f.round(1) if listing.respond_to?(:distance) && listing.distance
json.url listing_url(listing)
json.published_at listing.published_at
