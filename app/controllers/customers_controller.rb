class CustomersController < ApplicationController
  def create
    customer = Customer.new(customer_params)
    if customer.save
      render json: customer, status: :created
    else
      render json: { errors: customer.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def show
    customer = Customer.find_by(id: params[:id])
    if customer
      render json: customer, status: :ok
    else
      render json: { error: "Customer not found" }, status: :not_found
    end
  end

  private

  def customer_params
    source = params[:customer].is_a?(ActionController::Parameters) ? params[:customer] : params
    source.permit(:name, :email)
  end
end
