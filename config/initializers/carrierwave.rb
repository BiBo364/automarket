# Photos are stored on local disk in development/test and on S3 (fog-aws) in production.
CarrierWave.configure do |config|
  if Rails.env.production? && ENV["AWS_BUCKET"].present?
    config.storage = :fog
    config.fog_provider = "fog/aws"
    config.fog_credentials = {
      provider: "AWS",
      aws_access_key_id: ENV.fetch("AWS_ACCESS_KEY_ID"),
      aws_secret_access_key: ENV.fetch("AWS_SECRET_ACCESS_KEY"),
      region: ENV.fetch("AWS_REGION", "ap-southeast-1")
    }
    config.fog_directory = ENV.fetch("AWS_BUCKET")
    config.fog_public = true
    config.fog_attributes = { cache_control: "public, max-age=#{365.days.to_i}" }
  else
    config.storage = :file
    # Test uploads go to tmp/, never into public/.
    config.root = Rails.root.join("tmp/test_uploads") if Rails.env.test?
  end
end
