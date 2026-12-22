require "json"

class OrderEventsProducer
  TOPIC = "orders"

  def self.publish_order_created(order)
    publish(order, event_type: "order.created")
  end

  def self.publish_order_succeeded(order)
    publish(order, event_type: "order.succeeded", extra: { status: order.status })
  end

  def self.publish_order_failed(order, reason: "insufficient_stock")
    publish(order, event_type: "order.failed", extra: { reason: reason, status: order.status })
  end

  def self.publish(order, event_type:, extra: {})
    payload = {
      event_type: event_type,
      order_number: order.order_number,
      customer_id: order.customer_id,
      customer_email: order.customer.email,
      total_amount: order.total_amount.to_f,
      items: order.order_items.map do |item|
        {
          sku: item.sku,
          quantity: item.quantity,
          unit_price: item.unit_price.to_f
        }
      end,
      occurred_at: Time.current.iso8601
    }.merge(extra)
    Karafka.producer.produce_sync(
      topic: TOPIC,
      key: order.order_number,
      payload: payload.to_json
    )
  end
  private_class_method :publish
end
