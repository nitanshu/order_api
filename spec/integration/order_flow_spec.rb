require "rails_helper"

RSpec.describe "Order API end-to-end flow", type: :request do
  it "creates a customer, issues a JWT, creates an order, and enforces customer isolation" do
    # 1. Health check
    get "/up"
    expect(response).to have_http_status(:ok)

    # 2. Create primary customer
    email = "integration_#{SecureRandom.hex(4)}@example.com"
    post "/customers", params: { customer: { name: "Integration User", email: email } }, as: :json
    expect(response).to have_http_status(:created)
    customer_id = response.parsed_body["id"]

    # 3. Show customer
    get "/customers/#{customer_id}"
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body["email"]).to eq(email)

    # 4. Issue JWT token
    post "/auth/token", params: { email: email }, as: :json
    expect(response).to have_http_status(:ok)
    token = response.parsed_body["token"]
    expect(response.parsed_body["customer_id"]).to eq(customer_id)

    auth_headers = { "Authorization" => "Bearer #{token}" }

    # 5. Create an order with multiple items
    post "/orders",
         params: {
           items: [
             { sku: "KB-101", quantity: 2, unit_price: 1500.00 },
             { sku: "MS-202", quantity: 1, unit_price: 750.50 }
           ]
         },
         headers: auth_headers,
         as: :json

    expect(response).to have_http_status(:created)
    order_body = response.parsed_body
    order_id = order_body["id"]
    expect(order_body["customer_id"]).to eq(customer_id)
    expect(order_body["status"]).to eq("pending_inventory")
    expect(order_body["order_number"]).to match(/\AORD-\d+-[0-9a-f]+\z/i)
    expect(order_body["total_amount"].to_d).to eq(BigDecimal("3750.50"))
    expect(order_body["order_items"].size).to eq(2)

    # 6. Retrieve the order as the owning customer
    get "/orders/#{order_id}", headers: auth_headers
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body["id"]).to eq(order_id)
    expect(response.parsed_body["order_items"].map { |i| i["sku"] }).to contain_exactly("KB-101", "MS-202")

    # 7. Another customer cannot access the order
    other_email = "other_#{SecureRandom.hex(4)}@example.com"
    post "/customers", params: { customer: { name: "Other User", email: other_email } }, as: :json
    expect(response).to have_http_status(:created)

    post "/auth/token", params: { email: other_email }, as: :json
    expect(response).to have_http_status(:ok)
    other_headers = { "Authorization" => "Bearer #{response.parsed_body["token"]}" }

    get "/orders/#{order_id}", headers: other_headers
    expect(response).to have_http_status(:not_found)

    # 8. Unauthenticated requests are rejected
    get "/orders/#{order_id}"
    expect(response).to have_http_status(:unauthorized)
  end
end
