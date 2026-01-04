require "rails_helper"

RSpec.describe "Api::SearchController", type: :request do
  let(:user) { create(:user) }

  before do
    allow_any_instance_of(Api::BaseController).to receive(:current_user).and_return(user)
  end

  describe "GET /api/search" do
    it "searches entries by term" do
      create(:entry, user: user, title: "Ruby on Rails", content: "Rails is great")
      create(:entry, user: user, title: "Python", content: "Python is also great")
      get "/api/search?term=Ruby", headers: auth_headers
      expect(response).to have_http_status(:success)
      json = json_response
      expect(json["_embedded"]["items"].length).to eq(1)
      expect(json["_embedded"]["items"].first["title"]).to include("Ruby")
    end

    it "paginates search results" do
      create_list(:entry, 35, user: user, title: "Test Article")
      get "/api/search?term=Test&page=2&perPage=10", headers: auth_headers
      json = json_response
      expect(json["page"]).to eq(2)
      expect(json["_embedded"]["items"].length).to eq(10)
      expect(json["_links"]).to be_present
      expect(json["_links"]["self"]).to be_present
      expect(json["_links"]["first"]).to be_present
      expect(json["_links"]["last"]).to be_present
      expect(json["_links"]["next"]).to be_present
    end
  end
end
