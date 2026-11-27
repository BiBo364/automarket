module Admin
  class DashboardController < BaseController
    def show
      @kpis = {
        users: User.count,
        dealers: User.dealer.count,
        published: Listing.published.count,
        revenue: Payment.paid.sum(:amount),
        inquiries_30d: Inquiry.where(created_at: 30.days.ago..).count
      }
      @listings_by_make = Listing.published.joins(car_model: :make).group("makes.name")
                                 .order("count_all DESC").limit(10).count
      @avg_price_by_body = Listing.published.group(:body_type).average(:price)
                                  .to_h { |body, avg| [ body.humanize, (avg.to_f / 1_000_000).round ] }
      @listings_per_week = Listing.group_by_week(:created_at, last: 12).count
      @revenue_per_month = Payment.paid.group_by_month(:paid_at, last: 6).sum(:amount)
      @top_dealers = TopDealersQuery.new.call(limit: 10)
      @recent_payments = Payment.includes(:user, :listing).order(created_at: :desc).limit(8)
    end
  end
end
