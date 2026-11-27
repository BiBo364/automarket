Stripe.api_key = ENV["STRIPE_SECRET_KEY"]

Rails.application.config.x.stripe = ActiveSupport::OrderedOptions.new.tap do |stripe|
  stripe.publishable_key = ENV["STRIPE_PUBLISHABLE_KEY"]
  stripe.webhook_secret = ENV["STRIPE_WEBHOOK_SECRET"]
  # "Featured listing" boost: price in VND (Stripe treats VND as a zero-decimal currency).
  stripe.feature_price = 99_000
  stripe.feature_days = 7
end
