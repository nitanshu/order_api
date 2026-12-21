# Public controller for creating and retrieving customer records.
class CustomersController < ApplicationController
  # POST /customers
  # Creates a new customer and returns it with 201 Created, or validation errors with 422.
  def create
    customer = Customer.new(customer_params)
    if customer.save
      render json: customer, status: :created
    else
      render json: { errors: customer.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # GET /customers/:id
  # Returns the requested customer with 200 OK, or 404 if not found.
  def show
    customer = Customer.find_by(id: params[:id])
    if customer
      render json: customer, status: :ok
    else
      render json: { error: "Customer not found" }, status: :not_found
    end
  end

  private

  # Permits `name` and `email` from either nested `{ customer: ... }` or top-level params.
  def customer_params
    source = params[:customer].is_a?(ActionController::Parameters) ? params[:customer] : params
    source.permit(:name, :email)
  end
end
