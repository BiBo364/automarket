require "rails_helper"

RSpec.describe "API v1 listings" do
  let(:make) { create(:make, name: "Toyota") }
  let(:vios) { create(:car_model, make: make, name: "Vios") }

  it "returns published listings as JSON with pagination meta" do
    create_list(:listing, 3, car_model: vios)
    create(:listing, :draft, car_model: vios)

    get api_v1_listings_path, params: { limit: 2 }

    expect(response).to have_http_status(:ok)
    json = response.parsed_body
    expect(json["data"].size).to eq(2)
    expect(json["meta"]).to include("count" => 3, "pages" => 2, "page" => 1, "next_page" => 2)
    expect(json["data"].first).to include("make" => "Toyota", "model" => "Vios", "price" => 500_000_000,
                                          "price_formatted" => "500.000.000 ₫")
  end

  it "applies the same filters as the website" do
    create(:listing, car_model: vios, price: 300_000_000)
    create(:listing, car_model: vios, price: 800_000_000)

    get api_v1_listings_path, params: { max_price: 500_000_000 }

    expect(response.parsed_body["data"].pluck("price")).to eq([ 300_000_000 ])
  end

  it "caps the page size" do
    get api_v1_listings_path, params: { limit: 1000 }
    expect(response.parsed_body["meta"]["limit"]).to eq(Api::V1::ListingsController::MAX_LIMIT)
  end

  it "shows one listing and 404s for drafts" do
    listing = create(:listing, car_model: vios)
    get api_v1_listing_path(listing)
    expect(response.parsed_body["data"]).to include("id" => listing.id, "seller" => listing.user.display_name)

    get api_v1_listing_path(create(:listing, :draft))
    expect(response).to have_http_status(:not_found)
    expect(response.parsed_body).to eq("error" => "not_found")
  end

  it "lists makes with their models" do
    vios
    get api_v1_makes_path
    expect(response.parsed_body["data"]).to eq([ { "id" => make.id, "name" => "Toyota", "slug" => "toyota",
                                                   "models" => [ { "id" => vios.id, "name" => "Vios" } ] } ])
  end
end
