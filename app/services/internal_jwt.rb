# Encodes and verifies short-lived service-to-service JWTs using `INTERNAL_JWT_SECRET`.
class InternalJwt
  ALGORITHM = "HS256"

  # Mints an internal JWT with issuer (`iss`), audience (`aud`), issued-at (`iat`), and expiration (`exp`).
  def self.encode(audience:, issuer:, exp: 5.minutes.from_now)
    payload = {
      iss: issuer,
      aud: audience,
      iat: Time.current.to_i,
      exp: exp.to_i
    }
    JWT.encode(payload, secret, ALGORITHM)
  end

  # Decodes and validates an internal JWT against expected audience, allowed issuers, and expiration.
  # Returns nil on any JWT verification or decode failure.
  def self.decode(token, expected_audience:, allowed_issuers:)
    decoded, = JWT.decode(
      token,
      secret,
      true,
      {
        algorithm: ALGORITHM,
        verify_iss: true,
        iss: Array(allowed_issuers),
        verify_aud: true,
        aud: expected_audience,
        verify_expiration: true
      }
    )
    ActiveSupport::HashWithIndifferentAccess.new(decoded)
  rescue JWT::DecodeError
    nil
  end

  # Fetches the HMAC signing secret for internal service JWTs from the environment.
  def self.secret
    ENV.fetch("INTERNAL_JWT_SECRET")
  end
  private_class_method :secret
end
