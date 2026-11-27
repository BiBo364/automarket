module Dealer
  class InquiriesController < ApplicationController
    before_action :authenticate_user!

    # Marks an inquiry as read (or unread again).
    def update
      inquiry = Inquiry.find(params[:id])
      authorize! :update, inquiry
      inquiry.update!(read_at: params[:read] == "0" ? nil : Time.current)
      redirect_to dealer_dashboard_path(anchor: "inquiries"), status: :see_other
    end
  end
end
