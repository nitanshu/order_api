class AuthController < ApplicationController
  def token
    customer = Customer.find_by(email: params[:email])
    if customer
      jwt = JsonWebToken.encode(customer_id: customer.id)
      render json: { token: jwt, customer_id: customer.id }, status: :ok
    else
      render json: { error: "Customer not found" }, status: :not_found
    end
  end
end
