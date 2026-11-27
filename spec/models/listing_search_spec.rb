require "rails_helper"

RSpec.describe ListingSearch do
  let(:toyota) { create(:make, name: "Toyota") }
  let(:honda) { create(:make, name: "Honda") }
  let(:vios) { create(:car_model, make: toyota, name: "Vios") }
  let(:civic) { create(:car_model, make: honda, name: "Civic") }

  let!(:cheap_vios) { create(:listing, car_model: vios, price: 350_000_000, year: 2018, transmission: :manual) }
  let!(:new_vios) { create(:listing, car_model: vios, price: 520_000_000, year: 2023) }
  let!(:civic_hanoi) do
    create(:listing, car_model: civic, price: 700_000_000, year: 2021, city: "Ha Noi", latitude: 21.03, longitude: 105.85)
  end
  let!(:draft) { create(:listing, :draft, car_model: vios) }

  def search(**params)
    described_class.new(params).results.to_a
  end

  it "returns only published listings" do
    expect(search).to contain_exactly(cheap_vios, new_vios, civic_hanoi)
  end

  it "matches the keyword against title, make and model" do
    expect(search(q: "civic")).to contain_exactly(civic_hanoi)
    expect(search(q: "toyota")).to contain_exactly(cheap_vios, new_vios)
  end

  it "treats LIKE wildcards in the keyword literally" do
    expect(search(q: "%")).to be_empty
  end

  it "filters by make slug, price range, year range and gearbox" do
    expect(search(make: "honda")).to contain_exactly(civic_hanoi)
    expect(search(min_price: 400_000_000, max_price: 600_000_000)).to contain_exactly(new_vios)
    expect(search(min_year: 2020)).to contain_exactly(new_vios, civic_hanoi)
    expect(search(transmission: "manual")).to contain_exactly(cheap_vios)
  end

  it "ignores unknown enum values instead of failing" do
    expect(search(fuel_type: "steam")).to contain_exactly(cheap_vios, new_vios, civic_hanoi)
  end

  it "finds cars within a radius of a city centre" do
    results = search(near_city: "Ha Noi", radius_km: 25)
    expect(results).to contain_exactly(civic_hanoi)
    expect(results.first.distance).to be < 25
  end

  it "sorts by price" do
    expect(search(sort: "price_asc")).to eq([ cheap_vios, new_vios, civic_hanoi ])
    expect(search(sort: "price_desc").first).to eq(civic_hanoi)
  end

  it "puts featured listings first in the default order" do
    cheap_vios.update!(featured_until: 2.days.from_now)
    expect(search.first).to eq(cheap_vios)
  end
end
