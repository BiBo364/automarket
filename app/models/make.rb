class Make < ApplicationRecord
  has_many :car_models, -> { order(:name) }, dependent: :restrict_with_error, inverse_of: :make
  has_many :listings, through: :car_models

  validates :name, presence: true, uniqueness: { case_sensitive: false }, length: { maximum: 60 }
  validates :slug, presence: true, uniqueness: true

  before_validation { self.slug = name.to_s.parameterize if slug.blank? }

  scope :alphabetical, -> { order(:name) }

  def to_param
    slug
  end
end
