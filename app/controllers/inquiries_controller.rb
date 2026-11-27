class InquiriesController < ApplicationController
  before_action :authenticate_user!

  def create
    @listing = Listing.accessible_by(current_ability).find(params[:listing_id])
    @inquiry = @listing.inquiries.build(inquiry_params.merge(user: current_user))
    authorize! :create, @inquiry

    if @listing.user_id == current_user.id
      redirect_to @listing, alert: "You can't send an inquiry about your own listing."
    elsif @inquiry.save
      redirect_to @listing, notice: "Message sent — the seller will reply by email."
    else
      redirect_to @listing, alert: @inquiry.errors.full_messages.to_sentence
    end
  end

  private

  def inquiry_params
    params.expect(inquiry: %i[name email phone message])
  end
end
