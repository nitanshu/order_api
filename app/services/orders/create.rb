require "bigdecimal"
require "securerandom"

module Orders
  class Create
    INITIAL_STATUS = "pending_inventory"

    def self.call(customer:, items:)
      new(customer: customer, items: items).call
    end

    def initialize(customer:, items:)
      @customer = customer
      @items = items
    end

    def call
      raise ArgumentError, "items cannot be empty" if @items.blank?

      normalized_items = @items.map { |item| normalize_item(item) }
      total_amount = normalized_items.sum do |item|
        item[:quantity] * item[:unit_price]
      end

      ActiveRecord::Base.transaction do
        order = @customer.orders.create!(
          order_number: generate_order_number,
          status: INITIAL_STATUS,
          total_amount: total_amount
        )

        normalized_items.each do |item|
          order.order_items.create!(
            sku: item[:sku],
            quantity: item[:quantity],
            unit_price: item[:unit_price]
          )
        end

        order
      end
    end

    private

    def normalize_item(item)
      hash = item.to_h.symbolize_keys
      {
        sku: hash[:sku],
        quantity: hash[:quantity].to_i,
        unit_price: BigDecimal(hash[:unit_price].to_s)
      }
    end

    def generate_order_number
      "ORD-#{Time.current.to_i}-#{SecureRandom.hex(4)}"
    end
  end
end
