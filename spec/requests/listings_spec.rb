require "rails_helper"

RSpec.describe "Listings" do
  let(:dealer) { create(:dealer) }
  let(:car_model) { create(:car_model) }

  describe "GET /listings" do
    it "lists published cars with filters and pagination" do
      create_list(:listing, 14, car_model: car_model)
      create(:listing, :draft, title: "Hidden draft car")

      get listings_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("14 cars found")
      expect(response.body).not_to include("Hidden draft car")
      expect(response.body).to include("page=2") # 12 per page

      get listings_path, params: { search: { min_price: 900_000_000 } }
      expect(response.body).to include("No cars match these filters")
    end
  end

  describe "GET /listings/:id" do
    let(:listing) { create(:listing, title: "Honda City RS 2022") }

    it "redirects to the canonical slug URL and counts the view" do
      get listing_path(listing.id)
      expect(response).to redirect_to(listing_path(listing))
      expect(response).to have_http_status(:moved_permanently)

      expect { get listing_path(listing) }.to change { listing.reload.views_count }.by(1)
      expect(response.body).to include("Honda City RS 2022", "application/ld+json", "schema.org")
    end

    it "does not count the seller's own views" do
      sign_in listing.user
      expect { get listing_path(listing) }.not_to(change { listing.reload.views_count })
    end

    it "hides drafts from the public" do
      draft = create(:listing, :draft)
      get listing_path(draft)
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "POST /listings" do
    let(:params) do
      { listing: { title: "Kia Seltos Premium 2022", car_model_id: car_model.id, year: 2022, price: 610_000_000,
                   mileage_km: 25_000, fuel_type: "petrol", transmission: "automatic", body_type: "suv",
                   city: "Da Nang", status: "published",
                   photo_files: [ fixture_file_upload("car.png", "image/png") ] } }
    end

    it "lets a dealer post a car with photos" do
      sign_in dealer
      expect { post listings_path, params: params }.to change(dealer.listings, :count).by(1)
      listing = dealer.listings.last
      expect(response).to redirect_to(listing_path(listing))
      expect(listing.photos.size).to eq(1)
      photo = listing.photos.first.reload
      expect(photo.image.identifier).to match(/\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\.png\z/) # random, not the upload name
      expect(File.exist?(photo.image.path)).to be(true)
      expect(listing.published_at).to be_present
    end

    it "rejects files that are not images" do
      sign_in dealer
      params[:listing][:photo_files] = [ fixture_file_upload("not-an-image.txt", "text/plain") ]
      expect { post listings_path, params: params }.not_to change(Listing, :count)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "is not allowed for buyers" do
      sign_in create(:user)
      expect { post listings_path, params: params }.not_to change(Listing, :count)
      expect(response).to redirect_to(root_path)
    end

    it "sends guests to sign in" do
      post listings_path, params: params
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "PATCH /listings/:id" do
    it "lets the owner mark the car sold but not someone else's" do
      listing = create(:listing, user: dealer)
      sign_in dealer
      patch listing_path(listing), params: { listing: { status: "sold" } }
      expect(listing.reload).to be_sold

      other = create(:listing)
      patch listing_path(other), params: { listing: { price: 1 } }
      expect(other.reload.price).not_to eq(1)
    end
  end

  describe "DELETE /listings/:id" do
    it "deletes the owner's listing" do
      listing = create(:listing, user: dealer)
      sign_in dealer
      expect { delete listing_path(listing) }.to change(Listing, :count).by(-1)
      expect(response).to redirect_to(dealer_dashboard_path)
    end
  end
end
