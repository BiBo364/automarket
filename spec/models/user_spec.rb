require "rails_helper"

RSpec.describe User do
  it { is_expected.to validate_presence_of(:name) }
  it { is_expected.to have_many(:listings).dependent(:destroy) }
  it { is_expected.to have_many(:favorite_listings).through(:favorites) }

  it "requires a dealership name for dealers only" do
    expect(build(:user, role: :buyer, dealership_name: nil)).to be_valid
    dealer = build(:dealer, dealership_name: nil)
    expect(dealer).not_to be_valid
    expect(dealer.errors[:dealership_name]).to be_present
  end

  it "rejects malformed phone numbers" do
    expect(build(:user, phone: "abc")).not_to be_valid
    expect(build(:user, phone: "+84 912 345 678")).to be_valid
  end

  describe "#display_name" do
    it "uses the dealership name for dealers" do
      expect(build(:dealer, name: "Lan", dealership_name: "Saigon Auto").display_name).to eq("Saigon Auto")
      expect(build(:user, name: "Lan").display_name).to eq("Lan")
    end
  end
end
