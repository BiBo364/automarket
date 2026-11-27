module ListingsHelper
  def enum_options(enum_hash)
    enum_hash.keys.map { |key| [ key.humanize, key ] }
  end

  def year_options
    (Listing::MIN_YEAR..Date.current.year + 1).to_a.reverse
  end

  def price_options
    [ 200, 300, 400, 500, 700, 1_000, 1_500, 2_000, 3_000 ].map { |m| [ short_vnd(m * 1_000_000), m * 1_000_000 ] }
  end

  def car_model_options(selected_make = nil)
    makes = Make.includes(:car_models).alphabetical
    makes = makes.where(slug: selected_make) if selected_make.present?
    makes.map { |make| [ make.name, make.car_models.map { |model| [ model.name, model.id ] } ] }
  end

  # schema.org Car structured data — lets search engines show price and specs in results.
  def listing_json_ld(listing)
    data = {
      "@context" => "https://schema.org",
      "@type" => "Car",
      "name" => listing.title,
      "brand" => { "@type" => "Brand", "name" => listing.car_model.make.name },
      "model" => listing.car_model.name,
      "vehicleModelDate" => listing.year.to_s,
      "mileageFromOdometer" => { "@type" => "QuantitativeValue", "value" => listing.mileage_km, "unitCode" => "KMT" },
      "fuelType" => listing.fuel_type.humanize,
      "vehicleTransmission" => listing.transmission.humanize,
      "bodyType" => listing.body_type.humanize,
      "color" => listing.color,
      "image" => listing.photos.map { |photo| photo.image.url },
      "offers" => {
        "@type" => "Offer",
        "price" => listing.price,
        "priceCurrency" => "VND",
        "availability" => listing.sold? ? "https://schema.org/SoldOut" : "https://schema.org/InStock",
        "url" => listing_url(listing)
      }
    }.compact
    tag.script(data.to_json.html_safe, type: "application/ld+json") # rubocop:disable Rails/OutputSafety
  end
end
