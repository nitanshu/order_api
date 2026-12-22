# Represents a customer order containing one or more OrderItem line items.
class Order < ApplicationRecord
  belongs_to :customer
  has_many :order_items, dependent: :destroy

  validates :order_number, presence: true, uniqueness: true
  validates :status, presence: true
  validates :total_amount, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Commented out to avoid duplicate email from HTTP step; notifications now flow via Kafka order.succeeded
  # after_commit :enqueue_order_notification, on: :create
  after_commit :publish_order_created_event, on: :create

  private

  def enqueue_order_notification
    OrderNotificationWorker.perform_async(id)
  end

  def publish_order_created_event
    OrderEventsProducer.publish_order_created(self)
  rescue StandardError => e
    Rails.logger.error("[Order#publish_order_created_event] Failed for order=#{order_number}: #{e.class} - #{e.message}")
  end
end
