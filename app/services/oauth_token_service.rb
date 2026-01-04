require "jwt"
require "securerandom"

class OAuthTokenService
  ACCESS_TOKEN_EXPIRY = 1.hour
  REFRESH_TOKEN_EXPIRY = 7.days

  class << self
    def generate_access_token(user, client)
      payload = {
        user_id: user.id,
        client_id: client.client_id,
        type: "access",
        exp: (Time.current + access_token_expiry).to_i,
        iat: Time.current.to_i
      }
      JWT.encode(payload, jwt_secret, "HS256")
    end

    def generate_refresh_token(user, client)
      payload = {
        user_id: user.id,
        client_id: client.client_id,
        type: "refresh",
        exp: (Time.current + refresh_token_expiry).to_i,
        iat: Time.current.to_i
      }
      JWT.encode(payload, jwt_secret, "HS256")
    end

    def validate_token(token)
      decoded = JWT.decode(token, jwt_secret, true, { algorithm: "HS256" })
      decoded[0]
    rescue JWT::DecodeError, JWT::ExpiredSignature => e
      raise InvalidTokenError, e.message
    end

    def extract_user_from_token(token)
      payload = validate_token(token)
      User.find(payload["user_id"])
    rescue ActiveRecord::RecordNotFound
      raise InvalidTokenError, "User not found"
    end

    def access_token_expiry
      if Rails.application.config.respond_to?(:oauth_access_token_expiry) && Rails.application.config.oauth_access_token_expiry
        Rails.application.config.oauth_access_token_expiry
      else
        ACCESS_TOKEN_EXPIRY
      end
    end

    def refresh_token_expiry
      if Rails.application.config.respond_to?(:oauth_refresh_token_expiry) && Rails.application.config.oauth_refresh_token_expiry
        Rails.application.config.oauth_refresh_token_expiry
      else
        REFRESH_TOKEN_EXPIRY
      end
    end

    private

    def jwt_secret
      Rails.application.credentials.jwt_secret || Rails.application.secret_key_base
    end
  end

  class InvalidTokenError < StandardError; end
end
