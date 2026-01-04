require "json"

module Oauth
  class TokenController < ApplicationController
    skip_before_action :verify_authenticity_token
    protect_from_forgery with: :null_session

    def create
      grant_type = params[:grant_type]

      case grant_type
      when "password"
        handle_password_grant
      when "refresh_token"
        handle_refresh_token_grant
      else
        render_error("unsupported_grant_type", "Grant type must be 'password' or 'refresh_token'", :bad_request)
      end
    end

    private

    def handle_password_grant
      validate_password_params

      client = find_client
      return unless client

      user = authenticate_user
      return unless user

      generate_token_response(user, client)
    rescue ActionController::ParameterMissing => e
      render_error("invalid_request", e.message, :bad_request)
    end

    def handle_refresh_token_grant
      validate_refresh_token_params

      refresh_token = params[:refresh_token]
      payload = OauthTokenService.validate_token(refresh_token)

      unless payload["type"] == "refresh"
        return render_error("invalid_grant", "Invalid refresh token", :bad_request)
      end

      user = User.find(payload["user_id"])
      client = OauthClient.find_by(client_id: payload["client_id"])

      unless client
        return render_error("invalid_client", "Client not found", :bad_request)
      end

      # Validate client credentials
      unless OauthClient.find_by_credentials(params[:client_id], params[:client_secret])
        return render_error("invalid_client", "Invalid client credentials", :bad_request)
      end

      generate_token_response(user, client)
    rescue OauthTokenService::InvalidTokenError => e
      render_error("invalid_grant", e.message, :bad_request)
    rescue ActiveRecord::RecordNotFound
      render_error("invalid_grant", "User not found", :bad_request)
    rescue ActionController::ParameterMissing => e
      render_error("invalid_request", e.message, :bad_request)
    end

    def validate_password_params
      params.require(:grant_type)
      params.require(:client_id)
      params.require(:client_secret)
      params.require(:username)
      params.require(:password)
    end

    def validate_refresh_token_params
      params.require(:grant_type)
      params.require(:client_id)
      params.require(:client_secret)
      params.require(:refresh_token)
    end

    def authenticate_user
      user = User.find_by(username: params[:username])
      unless user&.authenticate(params[:password])
        render_error("invalid_grant", "Invalid username or password", :bad_request)
        return nil
      end
      user
    end

    def find_client
      client = OauthClient.find_by_credentials(params[:client_id], params[:client_secret])
      unless client
        render_error("invalid_client", "Invalid client credentials", :bad_request)
        return nil
      end
      client
    end

    def generate_token_response(user, client)
      access_token = OauthTokenService.generate_access_token(user, client)
      refresh_token = OauthTokenService.generate_refresh_token(user, client)
      expires_in = OauthTokenService.access_token_expiry.to_i

      render json: {
        access_token: access_token,
        refresh_token: refresh_token,
        token_type: "Bearer",
        expires_in: expires_in,
        scope: ""
      }, status: :ok
    end

    def render_error(error_code, error_description, status)
      render json: {
        error: error_code,
        error_description: error_description
      }, status: status
    end
  end
end
