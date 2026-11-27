class ListingMailer < ApplicationMailer
  def price_drop
    @user = params[:user]
    @listing = params[:listing]
    @old_price = params[:old_price]
    @new_price = params[:new_price]
    mail to: @user.email, subject: "Price drop: #{@listing.title}"
  end
end
