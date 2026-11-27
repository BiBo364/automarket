require "rails_helper"

RSpec.describe "Dashboards, admin and account pages" do
  describe "dealer dashboard" do
    it "shows the dealer's stats and is closed to buyers" do
      dealer = create(:dealer)
      listing = create(:listing, user: dealer, views_count: 42)
      inquiry = create(:inquiry, listing: listing)

      sign_in dealer
      get dealer_dashboard_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(listing.title, inquiry.name)

      patch dealer_inquiry_path(inquiry)
      expect(inquiry.reload.read_at).to be_present

      sign_in create(:user)
      get dealer_dashboard_path
      expect(response).to redirect_to(root_path)
    end
  end

  describe "admin" do
    it "renders charts and the dealer leaderboard for admins only" do
      create(:listing)
      create(:payment, status: :paid, paid_at: 1.day.ago)

      sign_in create(:dealer)
      get admin_root_path
      expect(response).to redirect_to(root_path)

      sign_in create(:admin)
      get admin_root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Top dealers", "Published listings by make")
    end

    it "changes a user's role but not the admin's own" do
      admin = create(:admin)
      user = create(:user)
      sign_in admin

      patch admin_user_path(user), params: { user: { role: "dealer", dealership_name: "x" } }
      expect(user.reload.role).to eq("buyer") # dealer needs a dealership name → validation error shown
      user.update!(dealership_name: "New Dealer")
      patch admin_user_path(user), params: { user: { role: "dealer" } }
      expect(user.reload).to be_dealer

      patch admin_user_path(admin), params: { user: { role: "buyer" } }
      expect(admin.reload).to be_admin
    end
  end

  describe "sign up" do
    it "never grants the admin role from the public form" do
      post user_registration_path, params: { user: { name: "Mallory", email: "m@example.com", password: "password123",
                                                     password_confirmation: "password123", role: "admin" } }
      expect(User.find_by(email: "m@example.com")).to be_buyer
    end

    it "creates dealer accounts with a dealership name" do
      post user_registration_path, params: { user: { name: "Lan", email: "lan@example.com", password: "password123",
                                                     password_confirmation: "password123", role: "dealer",
                                                     dealership_name: "Lan Auto" } }
      expect(User.find_by(email: "lan@example.com")).to have_attributes(role: "dealer", dealership_name: "Lan Auto")
    end
  end

  describe "SEO endpoints" do
    it "serves the sitemap and robots.txt" do
      listing = create(:listing)
      get sitemap_path
      expect(response.media_type).to eq("application/xml")
      expect(response.body).to include(listing_url(listing))

      get robots_path
      expect(response.body).to include("Sitemap: #{sitemap_url}", "Disallow: /admin")
    end
  end
end
