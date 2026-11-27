class CarModel < ApplicationRecord
  belongs_to :make
  has_many :listings, dependent: :restrict_with_error

  validates :name, presence: true, length: { maximum: 60 }
  validates :slug, presence: true, uniqueness: { scope: :make_id }

  before_validation { self.slug = name.to_s.parameterize if slug.blank? }

  def full_name
    "#{make.name} #{name}"
  end
end
