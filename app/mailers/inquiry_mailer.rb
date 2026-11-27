class InquiryMailer < ApplicationMailer
  # Tells the seller a buyer asked about one of their cars. Reply-To goes straight to the buyer.
  def new_inquiry
    @inquiry = params[:inquiry]
    @listing = @inquiry.listing
    mail to: @listing.user.email, reply_to: @inquiry.email,
         subject: "New inquiry about #{@listing.title}"
  end
end
