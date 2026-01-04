require "rails_helper"

RSpec.describe "Api::TagsController", type: :request do
  let(:user) { create(:user) }
  let(:tag) { create(:tag) }

  before do
    allow_any_instance_of(Api::BaseController).to receive(:current_user).and_return(user)
  end

  describe "GET /api/tags" do
    it "returns all tags" do
      create_list(:tag, 3)
      get "/api/tags", headers: auth_headers
      expect(response).to have_http_status(:success)
      json = json_response
      expect(json.length).to eq(3)
    end
  end

  describe "DELETE /api/tags/:id" do
    it "deletes a tag" do
      delete "/api/tags/#{tag.id}", headers: auth_headers
      expect(response).to have_http_status(:success)
      expect(Tag.find_by(id: tag.id)).to be_nil
    end
  end

  describe "DELETE /api/tag/label" do
    it "deletes tag by label" do
      tag = create(:tag, label: "test-tag")
      delete "/api/tag/label?tag=test-tag", headers: auth_headers
      expect(response).to have_http_status(:success)
      expect(Tag.find_by(id: tag.id)).to be_nil
    end
  end

  describe "DELETE /api/tags/label" do
    it "deletes multiple tags by labels" do
      tag1 = create(:tag, label: "tag1")
      tag2 = create(:tag, label: "tag2")
      delete "/api/tags/label?tags=tag1,tag2", headers: auth_headers
      expect(response).to have_http_status(:success)
      expect(Tag.find_by(id: tag1.id)).to be_nil
      expect(Tag.find_by(id: tag2.id)).to be_nil
    end
  end
end
