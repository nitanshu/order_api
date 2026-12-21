# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
rahul = Customer.find_or_create_by!(email: "rahul@example.com") do |c|
  c.name = "Rahul Sharma"
end

priya = Customer.find_or_create_by!(email: "priya@example.com") do |c|
  c.name = "Priya Nair"
end

order = Order.find_or_create_by!(order_number: "ORD-1000") do |o|
  o.customer = rahul
  o.total_amount = 4500.00
  o.status = "confirmed"
end

OrderItem.find_or_create_by!(order: order, sku: "KB-101") do |item|
  item.quantity = 1
  item.unit_price = 4500.00
end

puts "Seeded order_api: #{Customer.count} customers, #{Order.count} orders, #{OrderItem.count} items"
