require "rails_helper"

RSpec.describe Orders::Create do
  let(:customer) { Customer.create!(name: "Test User", email: "orders_create_#{SecureRandom.hex(4)}@example.com") }

  describe ".call" do
    it "creates an order and order items in a transaction with calculated total_amount" do
      items = [
        { sku: "SKU-1", quantity: 2, unit_price: 150.50 },
        { sku: "SKU-2", quantity: 1, unit_price: 99.00 }
      ]

      order = described_class.call(customer: customer, items: items)

      expect(order).to be_persisted
      expect(order.customer).to eq(customer)
      expect(order.status).to eq("pending_inventory")
      expect(order.order_number).to match(/\AORD-\d+-[0-9a-f]+\z/i)
      expect(order.total_amount).to eq(BigDecimal("400.00"))
      expect(order.order_items.count).to eq(2)
    end

    it "raises ArgumentError when items is empty" do
      expect {
        described_class.call(customer: customer, items: [])
      }.to raise_error(ArgumentError)
    end

    it "rolls back the order if an item is invalid" do
      items = [
        { sku: "SKU-1", quantity: 0, unit_price: 100.0 }
      ]

      expect {
        described_class.call(customer: customer, items: items)
      }.to raise_error(ActiveRecord::RecordInvalid)

      expect(Order.where(customer: customer).count).to eq(0)
    end
  end
end
