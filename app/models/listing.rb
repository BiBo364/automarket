class Listing < ApplicationRecord
  # City centres used for "near <city>" search, so search never calls the geocoding API.
  CITIES = {
    "Ho Chi Minh City" => [ 10.776889, 106.700806 ],
    "Ha Noi" => [ 21.028511, 105.804817 ],
    "Da Nang" => [ 16.054407, 108.202167 ],
    "Can Tho" => [ 10.045162, 105.746857 ],
    "Hai Phong" => [ 20.844912, 106.688084 ],
    "Binh Duong" => [ 10.980461, 106.674530 ],
    "Dong Nai" => [ 10.957413, 106.842687 ],
    "Nha Trang" => [ 12.238791, 109.196749 ]
  }.freeze
  MIN_YEAR = 1990
  MAX_PHOTOS = 8

  belongs_to :user
  belongs_to :car_model
  has_one :make, through: :car_model
  has_many :photos, -> { order(:position, :id) }, class_name: "ListingPhoto", dependent: :destroy,
                                                    inverse_of: :listing
  has_many :favorites, dependent: :destroy
  has_many :price_changes, -> { order(:created_at) }, dependent: :delete_all, inverse_of: :listing
  has_many :inquiries, dependent: :destroy
  has_many :payments, dependent: :destroy

  enum :fuel_type, { petrol: 0, diesel: 1, hybrid: 2, electric: 3 }, validate: true
  enum :transmission, { automatic: 0, manual: 1 }, validate: true
  enum :body_type, { sedan: 0, suv: 1, hatchback: 2, mpv: 3, pickup: 4, coupe: 5 }, validate: true
  enum :status, { draft: 0, published: 1, sold: 2 }, default: :draft, validate: true

  geocoded_by :full_address

  validates :title, presence: true, length: { maximum: 120 }
  validates :year, numericality: { only_integer: true, greater_than_or_equal_to: MIN_YEAR,
                                   less_than_or_equal_to: ->(_) { Date.current.year + 1 } }
  validates :price, numericality: { only_integer: true, greater_than: 0, less_than: 100_000_000_000 }
  validates :mileage_km, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than: 2_000_000 }
  validates :city, presence: true, inclusion: { in: CITIES.keys }
  validates :address, length: { maximum: 255 }
  validates :description, length: { maximum: 5_000 }

  before_validation :assign_slug
  before_save :stamp_published_at
  after_update :track_price_change, if: :saved_change_to_price?
  after_commit :schedule_geocoding, on: %i[create update], if: :location_changed_without_coordinates?

  scope :featured, -> { published.where(featured_until: Time.current..) }
  scope :featured_first, -> { order(Arel.sql("CASE WHEN listings.featured_until > CURRENT_TIMESTAMP THEN 0 ELSE 1 END")) }
  # Cards show photo, title, price and specs only; the API also prints make and model names.
  scope :for_cards, -> { includes(:photos) }
  scope :with_catalog, -> { includes(:photos, car_model: :make) }

  def to_param
    "#{id}-#{slug}"
  end

  def featured?
    featured_until&.future? || false
  end

  def full_address
    [ address, city, "Vietnam" ].compact_blank.join(", ")
  end

  def located?
    latitude.present? && longitude.present?
  end

  def cover_photo
    photos.first
  end

  def last_price_drop
    change = price_changes.last
    change if change && change.new_price < change.old_price
  end

  private

  def assign_slug
    self.slug = title.to_s.parameterize.first(80) if title_changed? || slug.blank?
  end

  def stamp_published_at
    self.published_at ||= Time.current if published?
  end

  def track_price_change
    old_price, new_price = saved_change_to_price
    price_changes.create!(old_price: old_price, new_price: new_price)
    # Enqueued after the transaction commits (Rails default), so the job sees the new price.
    PriceDropNotificationJob.perform_later(id, old_price, new_price) if new_price < old_price && published?
  end

  def location_changed_without_coordinates?
    (saved_change_to_address? || saved_change_to_city?) && !saved_change_to_latitude?
  end

  def schedule_geocoding
    GeocodeListingJob.perform_later(id)
  end
end
