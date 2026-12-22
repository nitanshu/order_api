require "json"

class InventoryConsumer < ApplicationConsumer
  def consume
    messages.each do |message|
      payload = message.payload.is_a?(String) ? JSON.parse(message.payload) : message.payload
      next unless payload["event_type"] == "inventory.reserved"

      order = Order.includes(:customer, :order_items).find_by(order_number: payload["order_number"])
      next unless order && order.status == "pending_inventory"

      order.update!(status: "confirmed")
      OrderEventsProducer.publish_order_succeeded(order)

      Rails.logger.info("[order_api] #{order.order_number} confirmed -> emitted order.succeeded")
    end
  end
end
