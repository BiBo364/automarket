require "rails_helper"
require "cancan/matchers"

RSpec.describe Ability do
  let(:dealer) { create(:dealer) }
  let(:own_listing) { create(:listing, user: dealer) }
  let(:other_listing) { create(:listing) }
  let(:draft) { create(:listing, :draft) }

  context "as a guest" do
    subject(:ability) { described_class.new(nil) }

    it { is_expected.to be_able_to(:read, other_listing) }
    it { is_expected.not_to be_able_to(:read, draft) }
    it { is_expected.not_to be_able_to(:create, Listing) }
    it { is_expected.not_to be_able_to(:create, Inquiry) }
  end

  context "as a buyer" do
    let(:buyer) { create(:user) }

    subject(:ability) { described_class.new(buyer) }

    it { is_expected.to be_able_to(:create, Inquiry) }
    it { is_expected.to be_able_to(:create, Favorite.new(user: buyer)) }
    it { is_expected.not_to be_able_to(:destroy, Favorite.new(user: dealer)) }
    it { is_expected.not_to be_able_to(:create, Listing) }
    it { is_expected.not_to be_able_to(:read, :dealer_dashboard) }
  end

  context "as a dealer" do
    subject(:ability) { described_class.new(dealer) }

    it { is_expected.to be_able_to(:create, Listing) }
    it { is_expected.to be_able_to(:update, own_listing) }
    it { is_expected.not_to be_able_to(:update, other_listing) }
    it { is_expected.to be_able_to(:create, Payment.new(listing: own_listing)) }
    it { is_expected.not_to be_able_to(:create, Payment.new(listing: other_listing)) }
    it { is_expected.to be_able_to(:read, :dealer_dashboard) }
    it { is_expected.not_to be_able_to(:manage, :all) }
  end

  context "as an admin" do
    subject(:ability) { described_class.new(create(:admin)) }

    it { is_expected.to be_able_to(:manage, :all) }
    it { is_expected.to be_able_to(:update, other_listing) }
  end
end
