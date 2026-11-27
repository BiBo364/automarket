require "rails_helper"

RSpec.describe Payment do
  describe "#mark_paid!" do
    let(:listing) { create(:listing) }
    let(:payment) { create(:payment, listing: listing) }

    it "marks the payment paid and features the listing for 7 days" do
      freeze_time do
        expect(payment.mark_paid!).to be(true)
        expect(payment.reload).to be_paid
        expect(listing.reload.featured_until).to eq(7.days.from_now)
      end
    end

    it "is idempotent — webhook and success redirect can both call it" do
      payment.mark_paid!
      expect { expect(payment.mark_paid!).to be(false) }.not_to(change { listing.reload.featured_until })
    end

    it "extends an active boost instead of restarting it" do
      freeze_time do
        listing.update!(featured_until: 3.days.from_now)
        payment.mark_paid!
        expect(listing.reload.featured_until).to eq(10.days.from_now)
      end
    end
  end
end
