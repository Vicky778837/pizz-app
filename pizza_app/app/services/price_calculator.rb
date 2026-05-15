require "bigdecimal"
require "bigdecimal/util"

class PriceCalculator
  def initialize(order, config: Rails.application.config.pizza)
    @order = order
    @config = config
  end

  def total
    subtotal = items_with_prices.sum { |entry| entry[:total] }
    subtotal -= promotion_savings
    subtotal = apply_discount(subtotal)
    subtotal.round(2)
  end

  private

  attr_reader :order, :config

  def items_with_prices
    @items_with_prices ||= order.items.map { |item| price_breakdown(item) }
  end

  def price_breakdown(item)
    multiplier   = size_multiplier(item["size"])
    base         = pizza_price(item["name"]) * multiplier
    extras_total = Array(item["add"]).sum { |ing| ingredient_price(ing) * multiplier }

    {
      item: item,
      base: base,
      extras: extras_total,
      total: base + extras_total
    }
  end

  def promotion_savings
    return 0.to_d if order.promotion_codes.blank?

    savings = 0.to_d
    order.promotion_codes.each do |code|
      promo = config[:promotions][code]
      next unless promo

      eligible = items_with_prices.select do |entry|
        entry[:item]["name"] == promo["target"] &&
          entry[:item]["size"] == promo["target_size"]
      end

      from = promo["from"].to_i
      to   = promo["to"].to_i
      next if from <= 0 || to >= from

      free_per_group = from - to
      groups         = eligible.size / from
      free_count     = groups * free_per_group

      cheapest_bases = eligible.map { |e| e[:base] }.sort.first(free_count) || []
      savings += cheapest_bases.sum
    end

    savings
  end

  def apply_discount(amount)
    return amount if order.discount_code.blank?

    discount = config[:discounts][order.discount_code]
    return amount unless discount

    percent = discount["deduction_in_percent"].to_d
    amount * (1 - percent / 100)
  end

  def size_multiplier(size)
    config[:size_multipliers].fetch(size).to_d
  end

  def pizza_price(name)
    config[:pizzas].fetch(name).to_d
  end

  def ingredient_price(name)
    config[:ingredients].fetch(name).to_d
  end
end
