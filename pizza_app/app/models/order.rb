class Order < ApplicationRecord
  STATE_OPEN = "OPEN".freeze
  STATE_COMPLETED = "COMPLETED".freeze

  scope :open_orders, -> { where(state: STATE_OPEN).order(:created_at_source) }

  def complete!
    update!(state: STATE_COMPLETED)
  end

  def total_price
    PriceCalculator.new(self).total
  end
end
