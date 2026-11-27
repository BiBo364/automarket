class ListingPhotoUploader < CarrierWave::Uploader::Base
  def store_dir
    "uploads/listing_photos/#{model.listing_id}"
  end

  def extension_allowlist
    %w[jpg jpeg png webp]
  end

  def content_type_allowlist
    %r{\Aimage/(jpeg|png|webp)\z}
  end

  def size_range
    1.byte..5.megabytes
  end

  # Random file names: no user-supplied names on disk / S3. The token lives on the model so the name stays the
  # same for every call while the record is saved (CarrierWave 3 calls #filename again after storing).
  def filename
    return if file.blank?

    "#{secure_token}.#{file.extension.downcase}"
  end

  private

  def secure_token
    ivar = :"@#{mounted_as}_secure_token"
    model.instance_variable_get(ivar) || model.instance_variable_set(ivar, SecureRandom.uuid)
  end
end
