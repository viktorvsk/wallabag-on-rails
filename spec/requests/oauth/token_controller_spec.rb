require "rails_helper"

# Load the service manually for tests
require_relative "../../../app/services/oauth_token_service"

RSpec.describe "OAuth::TokenController", type: :request do
  let(:user) { create(:user, username: "testuser", password: "password123") }
  let(:client) { create(:oauth_client, user: user) }

  describe "POST /oauth/v2/token" do
    context "with password grant type" do
      it "returns tokens for valid credentials" do
        post "/oauth/v2/token", params: {
          grant_type: "password",
          client_id: client.client_id,
          client_secret: client.client_secret,
          username: "testuser",
          password: "password123"
        }

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["access_token"]).to be_present
        expect(json["refresh_token"]).to be_present
        expect(json["token_type"]).to eq("Bearer")
        expect(json["expires_in"]).to be_present
        expect(json["scope"]).to eq("")
      end

      it "returns error for invalid username" do
        post "/oauth/v2/token", params: {
          grant_type: "password",
          client_id: client.client_id,
          client_secret: client.client_secret,
          username: "invalid",
          password: "password123"
        }

        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("invalid_grant")
      end

      it "returns error for invalid password" do
        post "/oauth/v2/token", params: {
          grant_type: "password",
          client_id: client.client_id,
          client_secret: client.client_secret,
          username: "testuser",
          password: "wrong"
        }

        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("invalid_grant")
      end

      it "returns error for invalid client credentials" do
        post "/oauth/v2/token", params: {
          grant_type: "password",
          client_id: "invalid",
          client_secret: "invalid",
          username: "testuser",
          password: "password123"
        }

        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("invalid_client")
      end

      it "returns error for missing parameters" do
        post "/oauth/v2/token", params: {
          grant_type: "password"
        }

        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("invalid_request")
      end
    end

    context "with refresh_token grant type" do
      let(:refresh_token) do
        OAuthTokenService.generate_refresh_token(user, client)
      end

      it "returns new tokens for valid refresh token" do
        post "/oauth/v2/token", params: {
          grant_type: "refresh_token",
          client_id: client.client_id,
          client_secret: client.client_secret,
          refresh_token: refresh_token
        }

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["access_token"]).to be_present
        expect(json["refresh_token"]).to be_present
        expect(json["token_type"]).to eq("Bearer")
      end

      it "returns error for invalid refresh token" do
        post "/oauth/v2/token", params: {
          grant_type: "refresh_token",
          client_id: client.client_id,
          client_secret: client.client_secret,
          refresh_token: "invalid.token.here"
        }

        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("invalid_grant")
      end

      it "returns error for access token used as refresh token" do
        access_token = OAuthTokenService.generate_access_token(user, client)
        post "/oauth/v2/token", params: {
          grant_type: "refresh_token",
          client_id: client.client_id,
          client_secret: client.client_secret,
          refresh_token: access_token
        }

        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("invalid_grant")
      end

      it "returns error for invalid client credentials" do
        post "/oauth/v2/token", params: {
          grant_type: "refresh_token",
          client_id: "invalid",
          client_secret: "invalid",
          refresh_token: refresh_token
        }

        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("invalid_client")
      end
    end

    context "with unsupported grant type" do
      it "returns error" do
        post "/oauth/v2/token", params: {
          grant_type: "authorization_code",
          client_id: client.client_id,
          client_secret: client.client_secret
        }

        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("unsupported_grant_type")
      end
    end
  end
end
