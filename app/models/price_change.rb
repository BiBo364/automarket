class PriceChange < ApplicationRecord
  belongs_to :listing, inverse_of: :price_changes

  validates :old_price, :new_price, numericality: { only_integer: true, greater_than: 0 }

  def drop?
    new_price < old_price
  end

  def percent
    ((new_price - old_price) * 100.0 / old_price).round(1)
  end
end
