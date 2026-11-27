# Stripe Checkout payment for the "Featured listing" boost.
class Payment < ApplicationRecord
  belongs_to :user
  belongs_to :listing

  enum :status, { pending: 0, paid: 1, failed: 2 }, default: :pending, validate: true

  validates :amount, numericality: { only_integer: true, greater_than: 0 }
  validates :stripe_session_id, uniqueness: true, allow_nil: true

  # Called from the webhook and from the success redirect; whichever arrives second is a no-op.
  def mark_paid!(days: Rails.configuration.x.stripe.feature_days)
    with_lock do
      return false if paid?

      update!(status: :paid, paid_at: Time.current)
      start = [ listing.featured_until, Time.current ].compact.max
      listing.update!(featured_until: start + days.days)
    end
    true
  end
end
