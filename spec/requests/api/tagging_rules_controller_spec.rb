require "rails_helper"

RSpec.describe "Api::TaggingRulesController", type: :request do
  let(:user) { create(:user) }

  before do
    allow_any_instance_of(Api::BaseController).to receive(:current_user).and_return(user)
  end

  describe "GET /api/taggingrule/export" do
    it "exports tagging rules" do
      rule = create(:tagging_rule, user: user, rule: { pattern: "test", tag: "test-tag" })
      get "/api/taggingrule/export", headers: auth_headers
      expect(response).to have_http_status(:success)
      json = json_response
      expect(json).to be_an(Array)
      expect(json.first["pattern"]).to eq("test")
    end
  end
end
