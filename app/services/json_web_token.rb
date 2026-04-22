class JsonWebToken
  ALGORITHM = "HS256"
  DEFAULT_EXPIRATION = 24.hours

  class << self
    def encode(payload, expires_at: DEFAULT_EXPIRATION.from_now)
      JWT.encode(payload.merge(exp: expires_at.to_i), secret, ALGORITHM)
    end

    def decode(token)
      payload, = JWT.decode(token, secret, true, { algorithm: ALGORITHM })
      payload
    end

    private

    def secret
      Rails.application.secret_key_base
    end
  end
end
