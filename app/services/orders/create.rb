require "bigdecimal"
require "securerandom"

module Orders
  # Creates an Order and its associated OrderItems atomically inside a database transaction.
  class Create
    INITIAL_STATUS = "pending_inventory"

    # Convenience entry point to instantiate and run the order creation service.
    def self.call(customer:, items:)
      new(customer: customer, items: items).call
    end

    def initialize(customer:, items:)
      @customer = customer
      @items = items
    end

    # Validates items, computes the total amount, and persists the Order and OrderItems atomically.
    # Raises ArgumentError if `items` is empty.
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

    # Coerces an item hash/params object into symbolized keys with integer quantity and BigDecimal unit_price.
    def normalize_item(item)
      hash = item.to_h.symbolize_keys
      {
        sku: hash[:sku],
        quantity: hash[:quantity].to_i,
        unit_price: BigDecimal(hash[:unit_price].to_s)
      }
    end

    # Generates a unique order number in the format `ORD-<unix_timestamp>-<random_hex>`.
    def generate_order_number
      "ORD-#{Time.current.to_i}-#{SecureRandom.hex(4)}"
    end
  end
end
