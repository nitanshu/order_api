class JsonWebToken
  ALGORITHM = "HS256"

  def self.encode(payload = {}, exp: 24.hours.from_now, **kwargs)
    data = payload.merge(kwargs).merge(exp: exp.to_i)
    JWT.encode(data, secret, ALGORITHM)
  end

  def self.decode(token)
    decoded, = JWT.decode(token, secret, true, { algorithm: ALGORITHM })
    ActiveSupport::HashWithIndifferentAccess.new(decoded)
  rescue JWT::DecodeError, JWT::ExpiredSignature
    nil
  end

  def self.secret
    ENV.fetch("JWT_SECRET")
  end
  private_class_method :secret
end
