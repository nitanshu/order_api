# Public authentication controller for issuing client JWT tokens.
class AuthController < ApplicationController
  # POST /auth/token
  # Looks up a customer by email and returns a signed JWT (`token`, `customer_id`) with 200,
  # or 404 if no matching customer exists.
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
