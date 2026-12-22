require "json"

class InventoryConsumer < ApplicationConsumer
  HANDLED_EVENTS = %w[inventory.reserved inventory.out_of_stock].freeze

  def consume
    messages.each do |message|
      payload = message.payload.is_a?(String) ? JSON.parse(message.payload) : message.payload
      event_type = payload["event_type"]
      next unless HANDLED_EVENTS.include?(event_type)

      order = Order.includes(:customer, :order_items).find_by(order_number: payload["order_number"])
      next unless order && order.status == "pending_inventory"

      Rails.logger.info("[order_api][InventoryConsumer#consume] Received event=#{event_type} order=#{order.order_number} (current status=#{order.status})")

      case event_type
      when "inventory.reserved"
        order.update!(status: "confirmed")
        OrderEventsProducer.publish_order_succeeded(order)
        Rails.logger.info("[order_api] #{order.order_number} confirmed -> emitted order.succeeded")
      when "inventory.out_of_stock"
        order.update!(status: "cancelled_out_of_stock")
        OrderEventsProducer.publish_order_failed(order, reason: payload["reason"] || "insufficient_stock")
        Rails.logger.info("[order_api] #{order.order_number} cancelled_out_of_stock -> emitted order.failed")
      end
    end
  end
end
