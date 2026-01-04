require "rails_helper"

RSpec.describe "Api::InformationController", type: :request do
  describe "GET /api/version" do
    it "returns version" do
      get "/api/version", headers: auth_headers
      expect(response).to have_http_status(:success)
      expect(response.body).to include("2.x")
    end
  end

  describe "GET /api/info" do
    it "returns application info" do
      get "/api/info", headers: auth_headers
      expect(response).to have_http_status(:success)
      json = json_response
      expect(json["appname"]).to eq("wallabag")
      expect(json["version"]).to eq("2.x")
      expect(json["allowed_registration"]).to be true
    end
  end
end
