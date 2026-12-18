module Authenticatable
  extend ActiveSupport::Concern

  private

  def authenticate_client!
    header = request.headers["Authorization"]
    token = header&.match(/\ABearer\s+(.+)\z/i)&.captures&.first
    payload = token.present? ? JsonWebToken.decode(token) : nil
    @current_customer = payload ? Customer.find_by(id: payload[:customer_id]) : nil

    return if @current_customer

    render json: { error: "Unauthorized" }, status: :unauthorized
  end
end
