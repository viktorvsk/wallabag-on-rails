require "rails_helper"

RSpec.describe OauthClient, type: :model do
  describe "validations" do
    it "validates presence of client_id" do
      client = OauthClient.new(client_secret: "secret")
      # Skip the before_validation callback for this test
      client.define_singleton_method(:generate_credentials) { }
      expect(client).not_to be_valid
      expect(client.errors[:client_id]).to be_present
    end

    it "validates uniqueness of client_id" do
      existing = create(:oauth_client)
      client = OauthClient.new(client_id: existing.client_id, client_secret: "secret")
      expect(client).not_to be_valid
      expect(client.errors[:client_id]).to be_present
    end

    it "validates presence of client_secret" do
      client = OauthClient.new(client_id: "test_id")
      # Skip the before_validation callback for this test
      client.define_singleton_method(:generate_credentials) { }
      expect(client).not_to be_valid
      expect(client.errors[:client_secret]).to be_present
    end
  end

  describe "associations" do
    it { should belong_to(:user).optional }
  end

  describe "before_validation" do
    it "generates client_id and client_secret if not provided" do
      client = OauthClient.new
      client.valid?
      expect(client.client_id).to be_present
      expect(client.client_secret).to be_present
    end

    it "does not override provided credentials" do
      client = OauthClient.new(client_id: "custom_id", client_secret: "custom_secret")
      client.valid?
      expect(client.client_id).to eq("custom_id")
      expect(client.client_secret).to eq("custom_secret")
    end
  end

  describe ".find_by_credentials" do
    let(:client) { create(:oauth_client) }

    it "finds client by matching credentials" do
      found = OauthClient.find_by_credentials(client.client_id, client.client_secret)
      expect(found).to eq(client)
    end

    it "returns nil for invalid credentials" do
      found = OauthClient.find_by_credentials("invalid", "invalid")
      expect(found).to be_nil
    end
  end
end
