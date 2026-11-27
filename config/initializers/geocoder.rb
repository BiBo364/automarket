# OpenStreetMap Nominatim: free, needs an identifying User-Agent and at most 1 request/second —
# geocoding therefore runs in a background job (GeocodeListingJob), never inside a web request.
Geocoder.configure(
  lookup: :nominatim,
  units: :km,
  timeout: 5,
  http_headers: { "User-Agent" => ENV.fetch("GEOCODER_USER_AGENT", "AutoMarket demo app") },
  cache: Rails.env.production? ? Geocoder::CacheStore::Generic.new(Rails.cache, {}) : nil
)
