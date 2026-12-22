require "json"

class InventoryConsumer < ApplicationConsumer
  def consume
    messages.each do |message|
      payload = message.payload.is_a?(String) ? JSON.parse(message.payload) : message.payload
      order = Order.find_by(order_number: payload["order_number"])

      if order.nil?
        Rails.logger.warn("[order_api InventoryConsumer] Order not found: #{payload['order_number']}")
        next
      end

      unless order.status == "pending_inventory"
        Rails.logger.info("[order_api InventoryConsumer] Skipping order=#{order.order_number} (status=#{order.status})")
        next
      end

      case payload["event_type"]
      when "inventory.reserved"
        order.update!(status: "confirmed")
        Rails.logger.info("[order_api InventoryConsumer] Order #{order.order_number} transitioned to confirmed")
      when "inventory.out_of_stock"
        order.update!(status: "cancelled_out_of_stock")
        Rails.logger.info("[order_api InventoryConsumer] Order #{order.order_number} transitioned to cancelled_out_of_stock")
      end
    end
  end
end
