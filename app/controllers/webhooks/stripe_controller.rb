module Webhooks
  # Stripe → app events. The signature check proves the request came from Stripe.
  class StripeController < ActionController::API
    def create
      event = Stripe::Webhook.construct_event(request.body.read, request.headers["Stripe-Signature"],
                                              Rails.configuration.x.stripe.webhook_secret.to_s)
      handle(event)
      head :ok
    rescue JSON::ParserError, Stripe::SignatureVerificationError
      head :bad_request
    end

    private

    def handle(event)
      session = event.data.object
      payment = Payment.find_by(stripe_session_id: session.id) if session.respond_to?(:id)
      return if payment.nil?

      case event.type
      when "checkout.session.completed", "checkout.session.async_payment_succeeded"
        payment.mark_paid! if session.payment_status == "paid"
      when "checkout.session.expired", "checkout.session.async_payment_failed"
        payment.update!(status: :failed) if payment.pending?
      end
    end
  end
end
