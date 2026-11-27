require "rails_helper"

RSpec.describe "Favorites and inquiries" do
  let(:buyer) { create(:user) }
  let(:listing) { create(:listing) }

  before { sign_in buyer }

  describe "favorites" do
    it "saves and unsaves a car with Turbo Stream responses" do
      expect { post listing_favorite_path(listing), as: :turbo_stream }.to change { listing.reload.favorites_count }.by(1)
      expect(response.media_type).to eq(Mime[:turbo_stream])
      expect(response.body).to include("bi-heart-fill")

      # Saving twice does not create a duplicate
      expect { post listing_favorite_path(listing), as: :turbo_stream }.not_to change(Favorite, :count)

      expect { delete listing_favorite_path(listing), as: :turbo_stream }.to change(Favorite, :count).by(-1)

      get favorites_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "inquiries" do
    let(:params) { { inquiry: { name: "Bao", email: "bao@example.com", message: "Still available?" } } }

    it "stores the message and emails the seller in the background" do
      expect { post listing_inquiries_path(listing), params: params }
        .to change(listing.inquiries, :count).by(1)
        .and have_enqueued_mail(InquiryMailer, :new_inquiry)
      expect(response).to redirect_to(listing_path(listing))
    end

    it "does not let sellers message their own listing" do
      sign_in listing.user
      expect { post listing_inquiries_path(listing), params: params }.not_to change(Inquiry, :count)
    end
  end
end
