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

    it "returns 404 when page is beyond total pages" do
      create_list(:entry, 25, user: user, title: "Test Article")
      get "/api/search?term=Test&page=108&perPage=10", headers: auth_headers
      expect(response).to have_http_status(:not_found)
      json = json_response
      expect(json["type"]).to eq("https://tools.ietf.org/html/rfc2616#section-10")
      expect(json["title"]).to eq("An error occurred")
      expect(json["status"]).to eq(404)
      expect(json["detail"]).to eq("Not Found")
    end

    it "clamps page 0 or negative to page 1" do
      create_list(:entry, 5, user: user, title: "Test Article")
      get "/api/search?term=Test&page=0&perPage=10", headers: auth_headers
      json = json_response
      expect(json["page"]).to eq(1)
      expect(json["pages"]).to eq(1)

      get "/api/search?term=Test&page=-5&perPage=10", headers: auth_headers
      json = json_response
      expect(json["page"]).to eq(1)
      expect(json["pages"]).to eq(1)
    end

    it "returns page 1 with empty items when total is 0" do
      get "/api/search?term=Nonexistent", headers: auth_headers
      json = json_response
      expect(json["page"]).to eq(1)
      expect(json["pages"]).to eq(1)
      expect(json["total"]).to eq(0)
      expect(json["_embedded"]["items"]).to eq([])
      expect(json["_links"]["next"]).to be_nil
    end

    it "returns 404 when requesting page 2 with total 0" do
      get "/api/search?term=Nonexistent&page=2", headers: auth_headers
      expect(response).to have_http_status(:not_found)
      json = json_response
      expect(json["status"]).to eq(404)
      expect(json["detail"]).to eq("Not Found")
    end

    it "does not include next link when on last page" do
      create_list(:entry, 25, user: user, title: "Test Article")
      get "/api/search?term=Test&page=3&perPage=10", headers: auth_headers
      json = json_response
      expect(json["page"]).to eq(3)
      expect(json["pages"]).to eq(3)
      expect(json["_links"]["next"]).to be_nil
      expect(json["_links"]["last"]).to be_present
    end

    it "clamps per_page to valid range" do
      create_list(:entry, 5, user: user, title: "Test Article")
      get "/api/search?term=Test&page=1&perPage=0", headers: auth_headers
      json = json_response
      expect(json["limit"]).to eq(1)

      get "/api/search?term=Test&page=1&perPage=200", headers: auth_headers
      json = json_response
      expect(json["limit"]).to eq(100)
    end

    it "allows page 1 when total is 0" do
      get "/api/search?term=Nonexistent&page=1&perPage=10", headers: auth_headers
      json = json_response
      expect(response).to have_http_status(:success)
      expect(json["page"]).to eq(1)
      expect(json["pages"]).to eq(1)
      expect(json["total"]).to eq(0)
    end
  end
end
