require "rails_helper"

RSpec.describe "Stripe webhook" do
  let(:secret) { "whsec_test_secret" }
  let(:payment) { create(:payment, stripe_session_id: "cs_test_webhook") }

  before { allow(Rails.configuration.x.stripe).to receive(:webhook_secret).and_return(secret) }

  def deliver(type, payment_status: "paid", signing_secret: secret)
    payload = {
      id: "evt_test", object: "event", type: type,
      data: { object: { id: payment.stripe_session_id, object: "checkout.session", payment_status: payment_status } }
    }.to_json
    timestamp = Time.current
    signature = Stripe::Webhook::Signature.compute_signature(timestamp, payload, signing_secret)
    post stripe_webhook_path, params: payload,
                              headers: { "Content-Type" => "application/json",
                                         "Stripe-Signature" => Stripe::Webhook::Signature.generate_header(timestamp, signature) }
  end

  it "marks the payment paid on checkout.session.completed" do
    deliver("checkout.session.completed")
    expect(response).to have_http_status(:ok)
    expect(payment.reload).to be_paid
    expect(payment.listing.reload).to be_featured
  end

  it "marks the payment failed when the session expires" do
    deliver("checkout.session.expired", payment_status: "unpaid")
    expect(payment.reload).to be_failed
  end

  it "rejects requests with a bad signature" do
    deliver("checkout.session.completed", signing_secret: "whsec_wrong")
    expect(response).to have_http_status(:bad_request)
    expect(payment.reload).to be_pending
  end
end
