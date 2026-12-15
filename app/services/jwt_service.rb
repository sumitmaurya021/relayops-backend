# frozen_string_literal: true

class JwtService
  ALGORITHM = "HS256"
  DEFAULT_EXPIRY = 24.hours

  class DecodeError < StandardError; end

  def self.encode(payload = {}, exp: DEFAULT_EXPIRY.from_now, **kwargs)
    claims = payload.merge(kwargs).merge(exp: exp.to_i)
    JWT.encode(claims, secret_key, ALGORITHM)
  end

  def self.decode(token)
    decoded, = JWT.decode(token, secret_key, true, { algorithm: ALGORITHM })
    ActiveSupport::HashWithIndifferentAccess.new(decoded)
  rescue JWT::DecodeError, JWT::ExpiredSignature => e
    raise DecodeError, e.message
  end

  def self.secret_key
    if Rails.env.production?
      ENV.fetch("JWT_SECRET")
    else
      ENV.fetch("JWT_SECRET", Rails.application.secret_key_base)
    end
  end
end
