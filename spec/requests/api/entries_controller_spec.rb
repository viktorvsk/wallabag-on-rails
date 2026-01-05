require "rails_helper"

RSpec.describe "Api::EntriesController", type: :request do
  let(:user) { create(:user) }
  let(:entry) { create(:entry, user: user) }

  before do
    allow_any_instance_of(Api::BaseController).to receive(:current_user).and_return(user)
  end

  describe "GET /api/entries" do
    it "returns entries" do
      create_list(:entry, 3, user: user)
      get "/api/entries", headers: auth_headers
      expect(response).to have_http_status(:success)
      json = json_response
      expect(json["_embedded"]["items"].length).to eq(3)
      expect(json["_links"]).to be_present
      item = json["_embedded"]["items"].first
      expect(item["user_name"]).to eq(user.username)
      expect(item["user_email"]).to eq(user.email)
      expect(item["tags"]).to be_an(Array)
      expect(item["annotations"]).to be_an(Array)
      expect(item["created_at"]).to match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/)
      expect(item["_links"]).to be_present
      expect(item["_links"]["self"]).to be_present
    end

    it "filters by archived status" do
      archived = create(:entry, user: user, archived: true)
      unarchived = create(:entry, user: user, archived: false)
      get "/api/entries?archive=1", headers: auth_headers
      json = json_response
      ids = json["_embedded"]["items"].map { |e| e["id"] }
      expect(ids).to include(archived.id)
      expect(ids).not_to include(unarchived.id)
    end

    it "filters by starred status" do
      starred = create(:entry, user: user, starred: true)
      unstarred = create(:entry, user: user, starred: false)
      get "/api/entries?starred=1", headers: auth_headers
      json = json_response
      ids = json["_embedded"]["items"].map { |e| e["id"] }
      expect(ids).to include(starred.id)
      expect(ids).not_to include(unstarred.id)
    end

    it "paginates results" do
      create_list(:entry, 35, user: user)
      get "/api/entries?page=2&perPage=10", headers: auth_headers
      json = json_response
      expect(json["page"]).to eq(2)
      expect(json["limit"]).to eq(10)
      expect(json["_embedded"]["items"].length).to eq(10)
      expect(json["_links"]).to be_present
      expect(json["_links"]["self"]).to be_present
      expect(json["_links"]["first"]).to be_present
      expect(json["_links"]["last"]).to be_present
      expect(json["_links"]["next"]).to be_present
    end
  end

  describe "GET /api/entries/:id" do
    it "returns a single entry" do
      get "/api/entries/#{entry.id}", headers: auth_headers
      expect(response).to have_http_status(:success)
      json = json_response
      expect(json["id"]).to eq(entry.id)
      expect(json["url"]).to eq(entry.url)
      expect(json["user_name"]).to eq(user.username)
      expect(json["user_email"]).to eq(user.email)
      expect(json["tags"]).to be_an(Array)
      expect(json["created_at"]).to match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/)
      expect(json["_links"]).to be_present
      expect(json["_links"]["self"]).to be_present
      expect(json["_links"]["self"]["href"]).to eq("/api/entries/#{entry.id}")
    end
  end

  describe "POST /api/entries" do
    it "creates an entry" do
      post "/api/entries", params: {
        url: "https://example.com/article",
        title: "Test Article"
      }, headers: auth_headers

      expect(response).to have_http_status(:created)
      json = json_response
      expect(json["url"]).to eq("https://example.com/article")
      expect(json["title"]).to eq("Test Article")
    end

    it "creates entry with tags" do
      post "/api/entries", params: {
        url: "https://example.com/article",
        tags: "tag1,tag2"
      }, headers: auth_headers

      expect(response).to have_http_status(:created)
      entry = Entry.last
      expect(entry.tags.pluck(:label)).to contain_exactly("tag1", "tag2")
    end
  end

  describe "PATCH /api/entries/:id" do
    it "updates an entry" do
      patch "/api/entries/#{entry.id}", params: {
        title: "Updated Title",
        starred: "1"
      }, headers: auth_headers

      expect(response).to have_http_status(:success)
      entry.reload
      expect(entry.title).to eq("Updated Title")
      expect(entry.starred).to be true
    end
  end

  describe "DELETE /api/entries/:id" do
    it "deletes an entry" do
      delete "/api/entries/#{entry.id}", headers: auth_headers
      expect(response).to have_http_status(:success)
      expect(Entry.find_by(id: entry.id)).to be_nil
    end
  end

  describe "GET /api/entries/exists" do
    it "checks if entry exists by URL" do
      get "/api/entries/exists?url=#{entry.url}", headers: auth_headers
      expect(response).to have_http_status(:success)
      expect(response.body).to eq("true")
    end

    it "returns false for non-existent URL" do
      get "/api/entries/exists?url=https://nonexistent.com", headers: auth_headers
      expect(response).to have_http_status(:success)
      expect(response.body).to eq("false")
    end
  end

  describe "GET /api/entries/:id/tags" do
    it "returns tags for entry" do
      tag1 = create(:tag)
      tag2 = create(:tag)
      entry.tags << [ tag1, tag2 ]
      get "/api/entries/#{entry.id}/tags", headers: auth_headers
      expect(response).to have_http_status(:success)
      json = json_response
      expect(json.length).to eq(2)
    end
  end

  describe "POST /api/entries/:id/tags" do
    it "adds tags to entry" do
      post "/api/entries/#{entry.id}/tags", params: {
        tags: "newtag1,newtag2"
      }, headers: auth_headers

      expect(response).to have_http_status(:redirect)
      entry.reload
      expect(entry.tags.pluck(:label)).to include("newtag1", "newtag2")
    end
  end
end
