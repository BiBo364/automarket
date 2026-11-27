# Search form object for the listings page and the JSON API. Every filter is optional; blank params are ignored.
class ListingSearch
  include ActiveModel::Model
  include ActiveModel::Attributes

  SORTS = {
    "newest" => { published_at: :desc },
    "price_asc" => { price: :asc },
    "price_desc" => { price: :desc },
    "year_desc" => { year: :desc },
    "mileage_asc" => { mileage_km: :asc }
  }.freeze
  RADII = [ 10, 25, 50, 100 ].freeze

  attribute :q, :string
  attribute :make, :string
  attribute :car_model_id, :integer
  attribute :min_price, :integer
  attribute :max_price, :integer
  attribute :min_year, :integer
  attribute :max_year, :integer
  attribute :fuel_type, :string
  attribute :transmission, :string
  attribute :body_type, :string
  attribute :city, :string
  attribute :near_city, :string
  attribute :lat, :float
  attribute :lng, :float
  attribute :radius_km, :integer, default: 25
  attribute :sort, :string, default: "newest"

  def results(scope = Listing.published)
    scope = scope.joins(car_model: :make)
    scope = filter_text(scope)
    scope = scope.where(makes: { slug: make }) if make.present?
    scope = scope.where(car_model_id: car_model_id) if car_model_id.present?
    scope = scope.where(price: min_price..) if min_price.present?
    scope = scope.where(price: ..max_price) if max_price.present?
    scope = scope.where(year: min_year..) if min_year.present?
    scope = scope.where(year: ..max_year) if max_year.present?
    scope = filter_enum(scope, :fuel_type, Listing.fuel_types)
    scope = filter_enum(scope, :transmission, Listing.transmissions)
    scope = filter_enum(scope, :body_type, Listing.body_types)
    scope = scope.where(city: city) if Listing::CITIES.key?(city)
    scope = filter_distance(scope)
    order(scope)
  end

  def origin
    return [ lat, lng ] if lat.present? && lng.present?

    Listing::CITIES[near_city]
  end

  def active_filters?
    attributes.except("sort", "radius_km").values.any?(&:present?)
  end

  private

  def filter_text(scope)
    return scope if q.blank?

    term = "%#{ActiveRecord::Base.sanitize_sql_like(q.strip)}%"
    scope.where("listings.title LIKE :term OR makes.name LIKE :term OR car_models.name LIKE :term", term: term)
  end

  def filter_enum(scope, name, mapping)
    value = public_send(name)
    mapping.key?(value) ? scope.where(name => value) : scope
  end

  # Geocoder adds a `distance` column computed in SQL (MySQL trig functions) and filters by radius.
  def filter_distance(scope)
    return scope if origin.blank?

    scope.near(origin, radius_km.clamp(1, 500), units: :km, order: false)
  end

  def order(scope)
    sort_key = SORTS.key?(sort) ? sort : "newest"
    scope = scope.featured_first if sort_key == "newest"
    scope.order(SORTS.fetch(sort_key)).order(id: :desc)
  end
end
