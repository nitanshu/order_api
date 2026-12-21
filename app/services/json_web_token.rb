# Encodes and decodes client-facing JWTs using HS256 and `JWT_SECRET`.
class JsonWebToken
  ALGORITHM = "HS256"

  # Signs a JWT containing the given payload and expiration timestamp (default: 24 hours).
  # Accepts either a positional hash or keyword arguments for payload claims.
  def self.encode(payload = {}, exp: 24.hours.from_now, **kwargs)
    data = payload.merge(kwargs).merge(exp: exp.to_i)
    JWT.encode(data, secret, ALGORITHM)
  end

  # Verifies and decodes a JWT string into a HashWithIndifferentAccess.
  # Returns nil if the token is invalid, tampered with, or expired.
  def self.decode(token)
    decoded, = JWT.decode(token, secret, true, { algorithm: ALGORITHM })
    ActiveSupport::HashWithIndifferentAccess.new(decoded)
  rescue JWT::DecodeError, JWT::ExpiredSignature
    nil
  end

  # Fetches the HMAC signing secret for client JWTs from the environment.
  def self.secret
    ENV.fetch("JWT_SECRET")
  end
  private_class_method :secret
end
