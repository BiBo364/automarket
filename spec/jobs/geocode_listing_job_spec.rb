require "rails_helper"

RSpec.describe GeocodeListingJob do
  let(:listing) { create(:listing, address: "12 Le Loi", latitude: nil, longitude: nil) }

  it "stores the coordinates returned by the geocoder" do
    Geocoder::Lookup::Test.add_stub(listing.full_address, [ { "coordinates" => [ 10.7731, 106.7030 ] } ])

    described_class.perform_now(listing.id)

    expect(listing.reload.latitude.to_f).to be_within(0.0001).of(10.7731)
    expect(listing.longitude.to_f).to be_within(0.0001).of(106.7030)
  end

  it "falls back to the city centre when the address is unknown" do
    Geocoder::Lookup::Test.add_stub(listing.full_address, [])

    described_class.perform_now(listing.id)

    expect([ listing.reload.latitude.to_f, listing.longitude.to_f ]).to eq(Listing::CITIES["Ho Chi Minh City"])
  end

  it "does nothing for a deleted listing" do
    expect { described_class.perform_now(0) }.not_to raise_error
  end
end
