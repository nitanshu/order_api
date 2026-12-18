require "rails_helper"

RSpec.describe JsonWebToken do
  let(:payload) { { customer_id: 42 } }

  describe ".encode and .decode" do
    it "encodes and decodes a payload using HS256" do
      token = described_class.encode(payload)
      decoded = described_class.decode(token)

      expect(decoded).to be_present
      expect(decoded[:customer_id]).to eq(42)
      expect(decoded["customer_id"]).to eq(42)
    end

    it "returns nil for an expired token" do
      token = described_class.encode(payload, exp: 1.minute.ago)

      expect(described_class.decode(token)).to be_nil
    end

    it "returns nil for an invalid token" do
      expect(described_class.decode("invalid.jwt.token")).to be_nil
    end

    it "returns nil when signed with a wrong secret" do
      wrong_token = JWT.encode({ customer_id: 42, exp: 1.hour.from_now.to_i }, "wrong_secret", "HS256")

      expect(described_class.decode(wrong_token)).to be_nil
    end
  end
end
