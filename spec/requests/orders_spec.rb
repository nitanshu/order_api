require "rails_helper"

RSpec.describe "Orders", type: :request do
  let(:customer) { Customer.create!(name: "Dave", email: "dave_#{SecureRandom.hex(4)}@example.com") }
  let(:other_customer) { Customer.create!(name: "Eve", email: "eve_#{SecureRandom.hex(4)}@example.com") }
  let(:token) { JsonWebToken.encode(customer_id: customer.id) }
  let(:headers) { { "Authorization" => "Bearer #{token}" } }

  describe "POST /orders" do
    it "returns 401 when Authorization header is missing" do
      post "/orders", params: { items: [ { sku: "A1", quantity: 1, unit_price: 10.0 } ] }, as: :json

      expect(response).to have_http_status(:unauthorized)
      expect(response.parsed_body["error"]).to eq("Unauthorized")
    end

    it "returns 401 when token is invalid" do
      post "/orders",
           params: { items: [ { sku: "A1", quantity: 1, unit_price: 10.0 } ] },
           headers: { "Authorization" => "Bearer invalid.token" },
           as: :json

      expect(response).to have_http_status(:unauthorized)
      expect(response.parsed_body["error"]).to eq("Unauthorized")
    end

    it "creates an order with order_items and returns 201" do
      post "/orders",
           params: { items: [ { sku: "KB-101", quantity: 2, unit_price: 1200.0 } ] },
           headers: headers,
           as: :json

      expect(response).to have_http_status(:created)
      body = response.parsed_body
      expect(body["customer_id"]).to eq(customer.id)
      expect(body["status"]).to eq("pending_inventory")
      expect(body["total_amount"].to_d).to eq(BigDecimal("2400.0"))
      expect(body["order_items"].length).to eq(1)
      expect(body["order_items"].first["sku"]).to eq("KB-101")
    end

    it "returns 422 when items is empty" do
      post "/orders", params: { items: [] }, headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /orders/:id" do
    it "returns 200 with order_items for the current customer's order" do
      order = Orders::Create.call(
        customer: customer,
        items: [ { sku: "MS-202", quantity: 1, unit_price: 500.0 } ]
      )

      get "/orders/#{order.id}", headers: headers

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["id"]).to eq(order.id)
      expect(body["order_items"].length).to eq(1)
      expect(body["order_items"].first["sku"]).to eq("MS-202")
    end

    it "returns 404 when trying to access another customer's order" do
      other_order = Orders::Create.call(
        customer: other_customer,
        items: [ { sku: "MS-202", quantity: 1, unit_price: 500.0 } ]
      )

      get "/orders/#{other_order.id}", headers: headers

      expect(response).to have_http_status(:not_found)
    end

    it "returns 401 without a valid token" do
      get "/orders/1"

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
