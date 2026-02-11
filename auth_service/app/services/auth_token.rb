class AuthToken
  class << self
    def encode(payload, expires_at: 24.hours.from_now)
      payload = payload.merge(exp: expires_at.to_i)
      JWT.encode(payload, secret_key, "HS256")
    end

    def decode(token)
      decoded = JWT.decode(token, secret_key, true, { algorithm: "HS256" })
      decoded.first
    end

    private

    def secret_key
      ENV["JWT_SECRET"].presence || Rails.application.secret_key_base
    end
  end
end
