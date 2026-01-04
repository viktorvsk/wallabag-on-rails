require "rails_helper"

# Load the service manually for tests
require_relative "../../app/services/oauth_token_service"

RSpec.describe OauthTokenService, type: :service do
  before do
    # Ensure the service is loaded
    load Rails.root.join("app/services/oauth_token_service.rb")
  end
  let(:user) { create(:user) }
  let(:client) { create(:oauth_client) }

  describe ".generate_access_token" do
    it "generates a valid JWT token" do
      token = described_class.generate_access_token(user, client)
      expect(token).to be_a(String)
      expect(token.split(".").length).to eq(3) # JWT has 3 parts
    end

    it "includes user_id and client_id in token" do
      token = described_class.generate_access_token(user, client)
      payload = described_class.validate_token(token)
      expect(payload["user_id"]).to eq(user.id)
      expect(payload["client_id"]).to eq(client.client_id)
      expect(payload["type"]).to eq("access")
    end
  end

  describe ".generate_refresh_token" do
    it "generates a valid JWT token" do
      token = described_class.generate_refresh_token(user, client)
      expect(token).to be_a(String)
      expect(token.split(".").length).to eq(3)
    end

    it "includes user_id and client_id in token" do
      token = described_class.generate_refresh_token(user, client)
      payload = described_class.validate_token(token)
      expect(payload["user_id"]).to eq(user.id)
      expect(payload["client_id"]).to eq(client.client_id)
      expect(payload["type"]).to eq("refresh")
    end
  end

  describe ".validate_token" do
    it "validates a valid token" do
      token = described_class.generate_access_token(user, client)
      payload = described_class.validate_token(token)
      expect(payload["user_id"]).to eq(user.id)
    end

    it "raises error for invalid token" do
      expect {
        described_class.validate_token("invalid.token.here")
      }.to raise_error(OauthTokenService::InvalidTokenError)
    end

    it "raises error for expired token" do
      allow(described_class).to receive(:access_token_expiry).and_return(-1.hour)
      token = described_class.generate_access_token(user, client)
      expect {
        described_class.validate_token(token)
      }.to raise_error(OauthTokenService::InvalidTokenError)
    end
  end

  describe ".extract_user_from_token" do
    it "extracts user from valid token" do
      token = described_class.generate_access_token(user, client)
      extracted_user = described_class.extract_user_from_token(token)
      expect(extracted_user).to eq(user)
    end

    it "raises error for invalid token" do
      expect {
        described_class.extract_user_from_token("invalid")
      }.to raise_error(OauthTokenService::InvalidTokenError)
    end

    it "raises error if user not found" do
      token = described_class.generate_access_token(user, client)
      user.destroy
      expect {
        described_class.extract_user_from_token(token)
      }.to raise_error(OauthTokenService::InvalidTokenError)
    end
  end
end
