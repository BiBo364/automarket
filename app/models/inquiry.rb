class Inquiry < ApplicationRecord
  belongs_to :listing
  belongs_to :user, optional: true

  validates :name, presence: true, length: { maximum: 100 }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, length: { maximum: 255 }
  validates :phone, format: { with: /\A\+?[0-9 ]{8,15}\z/ }, allow_blank: true
  validates :message, presence: true, length: { maximum: 2_000 }

  scope :unread, -> { where(read_at: nil) }
  scope :recent, -> { order(created_at: :desc) }

  after_create_commit :notify_seller

  private

  def notify_seller
    InquiryMailer.with(inquiry: self).new_inquiry.deliver_later
  end
end
