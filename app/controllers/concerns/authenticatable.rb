# Provides client JWT authentication for API controllers.
module Authenticatable
  extend ActiveSupport::Concern

  private

  # Extracts the Bearer token from the Authorization header, decodes it via JsonWebToken,
  # and loads `@current_customer`. Renders 401 Unauthorized if the token or customer is invalid.
  def authenticate_client!
    header = request.headers["Authorization"]
    token = header&.match(/\ABearer\s+(.+)\z/i)&.captures&.first
    payload = token.present? ? JsonWebToken.decode(token) : nil
    @current_customer = payload ? Customer.find_by(id: payload[:customer_id]) : nil

    return if @current_customer

    render json: { error: "Unauthorized" }, status: :unauthorized
  end
end
