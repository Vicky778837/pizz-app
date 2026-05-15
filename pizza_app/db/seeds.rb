require "json"

orders_path = Rails.root.join("..", "data", "orders.json")
orders_data = JSON.parse(File.read(orders_path))

orders_data.each do |o|
  Order.find_or_create_by!(external_id: o.fetch("id")) do |order|
    order.state             = o.fetch("state")
    order.created_at_source = Time.parse(o.fetch("createdAt"))
    order.items             = o.fetch("items")
    order.promotion_codes   = o.fetch("promotionCodes") || []
    order.discount_code     = o["discountCode"]
  end
end

puts "Seeded #{Order.count} orders."
