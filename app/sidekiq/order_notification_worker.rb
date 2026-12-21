# Sidekiq background job that dispatches an "order.created" email notification for a newly placed order.
class OrderNotificationWorker
  include Sidekiq::Job

  sidekiq_options queue: :default, retry: 5

  # Logs a structured error alert when all retries are exhausted and the job moves to the Dead set.
  sidekiq_retries_exhausted do |msg, ex|
    Rails.logger.error(
      "[OrderNotificationWorker] Retries exhausted — moving job to Dead set: " \
      "jid=#{msg['jid']} args=#{msg['args'].inspect} " \
      "error=#{ex.class}: #{ex.message}"
    )
  end

  # Loads the order and its customer, then posts a notification payload to NotificationClient.
  # No-ops silently if the order no longer exists.
  def perform(order_id)
    order = Order.includes(:customer).find_by(id: order_id)
    return if order.nil?

    NotificationClient.notify(
      recipient_id: order.customer_id.to_s,
      recipient_contact: order.customer.email,
      event_type: "order.created",
      source_service: "order_api",
      subject_type: "Order",
      subject_id: order.order_number,
      channel: "email",
      title: "Order Placed",
      body: "Your order #{order.order_number} for Rs. #{order.total_amount} has been placed.",
      metadata: {
        total_amount: order.total_amount.to_f,
        status: order.status
      }
    )
  end
end
