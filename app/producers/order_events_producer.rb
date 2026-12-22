require "json"

class OrderEventsProducer
  TOPIC = "orders"

  def self.publish_order_created(order)
    payload = {
      event_type: "order.created",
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
    }

    Karafka.producer.produce_sync(
      topic: TOPIC,
      key: order.order_number,
      payload: payload.to_json
    )
  end
end
