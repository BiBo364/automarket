# "Feature this listing" boost paid through Stripe Checkout (test mode).
# Payment is confirmed by the webhook; the success redirect also checks the session so local dev works
# without a public webhook URL. Payment#mark_paid! makes the two paths idempotent.
class PaymentsController < ApplicationController
  before_action :authenticate_user!

  def create
    listing = Listing.find(params[:listing_id])
    payment = current_user.payments.build(listing: listing, amount: stripe_config.feature_price, currency: "vnd")
    authorize! :create, payment

    return redirect_to(listing, alert: "Publish the listing before featuring it.") unless listing.published?
    return redirect_to(listing, alert: "Stripe is not configured (set STRIPE_SECRET_KEY in .env).") if Stripe.api_key.blank?

    payment.save!
    session = Stripe::Checkout::Session.create(
      mode: "payment",
      customer_email: current_user.email,
      line_items: [ {
        quantity: 1,
        price_data: {
          currency: payment.currency,
          unit_amount: payment.amount,
          product_data: { name: "Featured listing — #{stripe_config.feature_days} days", description: listing.title }
        }
      } ],
      metadata: { payment_id: payment.id, listing_id: listing.id },
      success_url: "#{payment_success_url}?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: payment_cancel_url
    )
    payment.update!(stripe_session_id: session.id)
    redirect_to session.url, allow_other_host: true, status: :see_other
  rescue Stripe::StripeError => e
    payment&.update(status: :failed) if payment&.persisted?
    Rails.logger.error("Stripe checkout failed: #{e.message}")
    redirect_to listing, alert: "Payment could not be started. Please try again."
  end

  def success
    session = Stripe::Checkout::Session.retrieve(params.require(:session_id))
    payment = current_user.payments.find_by!(stripe_session_id: session.id)
    payment.mark_paid! if session.payment_status == "paid"
    redirect_to payment.listing, notice: "Payment received — your listing is featured for #{stripe_config.feature_days} days."
  rescue Stripe::StripeError, ActiveRecord::RecordNotFound
    redirect_to dealer_dashboard_path, alert: "We could not confirm this payment yet. It will update automatically."
  end

  def cancel
    redirect_to dealer_dashboard_path, notice: "Payment cancelled — you were not charged."
  end

  private

  def stripe_config
    Rails.configuration.x.stripe
  end
end
