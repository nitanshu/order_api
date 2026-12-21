# Represents a customer order containing one or more OrderItem line items.
class Order < ApplicationRecord
  belongs_to :customer
  has_many :order_items, dependent: :destroy

  validates :order_number, presence: true, uniqueness: true
  validates :status, presence: true
  validates :total_amount, presence: true, numericality: { greater_than_or_equal_to: 0 }

  after_commit :enqueue_order_notification, on: :create

  private

  def enqueue_order_notification
    OrderNotificationWorker.perform_async(id)
  end
end
