require "rails_helper"

RSpec.describe "Featured listing payments (Stripe)" do
  let(:dealer) { create(:dealer) }
  let(:listing) { create(:listing, user: dealer) }

  around do |example|
    original = Stripe.api_key
    Stripe.api_key = "sk_test_dummy"
    example.run
  ensure
    Stripe.api_key = original
  end

  before { sign_in dealer }

  it "creates a pending payment and redirects to Stripe Checkout" do
    session = Stripe::Checkout::Session.construct_from(id: "cs_test_abc", url: "https://checkout.stripe.com/c/pay/cs_test_abc")
    allow(Stripe::Checkout::Session).to receive(:create).and_return(session)

    expect { post listing_payments_path(listing) }.to change(Payment, :count).by(1)

    expect(response).to redirect_to("https://checkout.stripe.com/c/pay/cs_test_abc")
    payment = Payment.last
    expect(payment).to have_attributes(stripe_session_id: "cs_test_abc", amount: 99_000, currency: "vnd", status: "pending")
    expect(Stripe::Checkout::Session).to have_received(:create).with(hash_including(
      mode: "payment", metadata: { payment_id: payment.id, listing_id: listing.id }
    ))
  end

  it "marks the payment paid on the success redirect" do
    payment = create(:payment, listing: listing, stripe_session_id: "cs_test_paid")
    allow(Stripe::Checkout::Session).to receive(:retrieve).with("cs_test_paid")
      .and_return(Stripe::Checkout::Session.construct_from(id: "cs_test_paid", payment_status: "paid"))

    get payment_success_path, params: { session_id: "cs_test_paid" }

    expect(response).to redirect_to(listing_path(listing))
    expect(payment.reload).to be_paid
    expect(listing.reload).to be_featured
  end

  it "refuses to feature another dealer's listing" do
    expect { post listing_payments_path(create(:listing)) }.not_to change(Payment, :count)
  end

  it "explains when Stripe is not configured" do
    Stripe.api_key = nil
    post listing_payments_path(listing)
    expect(response).to redirect_to(listing_path(listing))
    expect(flash[:alert]).to include("Stripe is not configured")
  end
end
