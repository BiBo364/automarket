class ListingPhoto < ApplicationRecord
  belongs_to :listing, inverse_of: :photos, touch: true

  mount_uploader :image, ListingPhotoUploader

  validates :image, presence: true
end
