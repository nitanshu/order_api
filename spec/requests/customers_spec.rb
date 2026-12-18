require "rails_helper"

RSpec.describe "Customers", type: :request do
  describe "POST /customers" do
    it "creates a customer and returns 201" do
      email = "new_customer_#{SecureRandom.hex(4)}@example.com"

      post "/customers", params: { customer: { name: "Bob", email: email } }, as: :json

      expect(response).to have_http_status(:created)
      body = response.parsed_body
      expect(body["name"]).to eq("Bob")
      expect(body["email"]).to eq(email)
    end

    it "returns 422 when params are invalid" do
      post "/customers", params: { customer: { name: "", email: "" } }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /customers/:id" do
    it "returns 200 for an existing customer" do
      customer = Customer.create!(name: "Carol", email: "carol_#{SecureRandom.hex(4)}@example.com")

      get "/customers/#{customer.id}"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["id"]).to eq(customer.id)
    end

    it "returns 404 when customer does not exist" do
      get "/customers/99999999"

      expect(response).to have_http_status(:not_found)
    end
  end
end
