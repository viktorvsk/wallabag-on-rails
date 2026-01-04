require "rails_helper"

RSpec.describe "Api::ConfigController", type: :request do
  describe "GET /api/config" do
    it "returns config" do
      get "/api/config", headers: auth_headers
      expect(response).to have_http_status(:success)
      expect(json_response).to be_a(Hash)
    end
  end
end
