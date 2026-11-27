require "rails_helper"

RSpec.describe TopDealersQuery do
  it "aggregates listings, views and inquiries per dealer without double counting" do
    busy = create(:dealer, dealership_name: "Busy Auto")
    quiet = create(:dealer, dealership_name: "Quiet Auto")
    a = create(:listing, user: busy, views_count: 100)
    create(:listing, user: busy, views_count: 50, status: :sold)
    create_list(:inquiry, 3, listing: a)
    create(:listing, user: quiet, views_count: 10)
    create(:listing, user: create(:admin)) # admins are not dealers

    rows = described_class.new.call(limit: 5)

    expect(rows.map(&:dealer)).to eq([ "Busy Auto", "Quiet Auto" ])
    busy_row = rows.first
    expect(busy_row.listings_count).to eq(2)
    expect(busy_row.published_count).to eq(1)
    expect(busy_row.views).to eq(150) # not multiplied by the 3 inquiries
    expect(busy_row.inquiries).to eq(3)
  end

  it "respects the limit" do
    create_list(:listing, 3)
    expect(described_class.new.call(limit: 2).size).to eq(2)
  end
end
