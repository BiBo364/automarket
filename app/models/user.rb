class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable

  # Admins are created from the console / seeds only — sign-up offers buyer or dealer.
  SIGN_UP_ROLES = %w[buyer dealer].freeze

  enum :role, { buyer: 0, dealer: 1, admin: 2 }, default: :buyer, validate: true

  has_many :listings, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :favorite_listings, through: :favorites, source: :listing
  has_many :inquiries, dependent: :nullify
  has_many :received_inquiries, through: :listings, source: :inquiries
  has_many :payments, dependent: :destroy

  validates :name, presence: true, length: { maximum: 100 }
  validates :dealership_name, presence: true, length: { maximum: 120 }, if: :dealer?
  validates :phone, format: { with: /\A\+?[0-9 ]{8,15}\z/ }, allow_blank: true

  def seller?
    dealer? || admin?
  end

  def display_name
    dealer? && dealership_name.present? ? dealership_name : name
  end
end
