require "rails_helper"

RSpec.describe "Auth", type: :request do
  describe "POST /auth/token" do
    it "returns a JWT token and customer_id for an existing customer" do
      customer = Customer.create!(name: "Alice", email: "alice_#{SecureRandom.hex(4)}@example.com")

      post "/auth/token", params: { email: customer.email }, as: :json

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["customer_id"]).to eq(customer.id)
      expect(body["token"]).to be_present

      decoded = JsonWebToken.decode(body["token"])
      expect(decoded[:customer_id]).to eq(customer.id)
    end

    it "returns 404 when customer is not found" do
      post "/auth/token", params: { email: "missing@example.com" }, as: :json

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["error"]).to eq("Customer not found")
    end
  end
end
