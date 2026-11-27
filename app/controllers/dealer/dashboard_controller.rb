module Dealer
  class DashboardController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :read, :dealer_dashboard

      listings = current_user.listings
      @pagy, @listings = pagy(listings.includes(car_model: :make).order(created_at: :desc), limit: 10)
      @stats = {
        published: listings.published.count,
        sold: listings.sold.count,
        views: listings.sum(:views_count),
        favorites: listings.sum(:favorites_count),
        unread_inquiries: current_user.received_inquiries.unread.count
      }
      @views_by_listing = listings.order(views_count: :desc).limit(8).pluck(:title, :views_count)
      @inquiries_per_day = current_user.received_inquiries.group_by_day(:created_at, last: 30).count
      @listings_by_status = listings.group(:status).count.transform_keys(&:humanize)
      @inquiries = current_user.received_inquiries.includes(:listing).recent.limit(10)
      @payments = current_user.payments.includes(:listing).order(created_at: :desc).limit(5)
    end
  end
end
