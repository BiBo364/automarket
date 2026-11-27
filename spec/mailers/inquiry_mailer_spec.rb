require "rails_helper"

RSpec.describe InquiryMailer do
  it "sends the inquiry to the seller with Reply-To set to the buyer" do
    inquiry = create(:inquiry, email: "buyer@example.com", message: "Can I see it on Saturday?")
    mail = described_class.with(inquiry: inquiry).new_inquiry

    expect(mail.to).to eq([ inquiry.listing.user.email ])
    expect(mail.reply_to).to eq([ "buyer@example.com" ])
    expect(mail.subject).to eq("New inquiry about #{inquiry.listing.title}")
    expect(mail.text_part.body.to_s).to include("Can I see it on Saturday?")
  end
end
