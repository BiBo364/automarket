require "rails_helper"

RSpec.describe PriceDropNotificationJob do
  let(:listing) { create(:listing, price: 450_000_000) }
  let!(:saver) { create(:favorite, listing: listing).user }

  before { create(:favorite, listing: listing, user: listing.user) } # the seller's own save is skipped

  it "emails everyone who saved the car except the seller" do
    perform_enqueued_jobs do
      described_class.perform_now(listing.id, 500_000_000, 450_000_000)
    end

    expect(ActionMailer::Base.deliveries.map(&:to)).to eq([ [ saver.email ] ])
    expect(ActionMailer::Base.deliveries.last.subject).to include(listing.title)
  end

  it "skips stale jobs when the price changed again" do
    listing.update_column(:price, 470_000_000)
    expect { described_class.perform_now(listing.id, 500_000_000, 450_000_000) }
      .not_to have_enqueued_mail(ListingMailer, :price_drop)
  end
end
