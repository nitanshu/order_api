# Authenticated controller for creating and viewing orders belonging to `@current_customer`.
class OrdersController < ApplicationController
  before_action :authenticate_client!

  # POST /orders
  # Creates an order with line items via `Orders::Create` and returns it with 201 Created.
  # Returns 422 Unprocessable Entity if items are empty or fail model validations.
  def create
    order = Orders::Create.call(customer: @current_customer, items: order_items_params)
    render json: order.as_json(include: :order_items), status: :created
  rescue ArgumentError => e
    render json: { error: e.message }, status: :unprocessable_entity
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
  end

  # GET /orders/:id
  # Fetches an order scoped strictly to `@current_customer` with its `order_items` (200 or 404).
  def show
    order = @current_customer.orders.includes(:order_items).find_by(id: params[:id])
    if order
      render json: order.as_json(include: :order_items), status: :ok
    else
      render json: { error: "Order not found" }, status: :not_found
    end
  end

  private

  # Extracts and permits item attributes (`sku`, `quantity`, `unit_price`) from `items` or `order[items]`.
  def order_items_params
    raw_items = params[:items].presence || params.dig(:order, :items) || []
    Array(raw_items).map do |item|
      item.is_a?(ActionController::Parameters) ? item.permit(:sku, :quantity, :unit_price) : item
    end
  end
end
