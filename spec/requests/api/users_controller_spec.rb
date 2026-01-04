require "rails_helper"

RSpec.describe "Api::UsersController", type: :request do
  describe "GET /api/user" do
    it "returns current user" do
      get "/api/user", headers: auth_headers
      expect(response).to have_http_status(:success)
      json = json_response
      expect(json["id"]).to be_present
      expect(json["username"]).to be_present
      expect(json["email"]).to be_present
    end
  end

  describe "PUT /api/user" do
    it "creates a new user" do
      put "/api/user", params: {
        username: "testuser",
        email: "test@example.com",
        password: "password123",
        client_name: "Test Client"
      }, headers: auth_headers

      expect(response).to have_http_status(:created)
      json = json_response
      expect(json["username"]).to eq("testuser")
      expect(json["default_client"]).to be_present
    end
  end
end
