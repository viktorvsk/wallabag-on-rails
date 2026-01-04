require "rails_helper"

RSpec.describe "Api::AnnotationsController", type: :request do
  let(:user) { create(:user) }
  let(:entry) { create(:entry, user: user) }

  before do
    allow_any_instance_of(Api::BaseController).to receive(:current_user).and_return(user)
  end

  describe "GET /api/annotations/:entry" do
    it "returns annotations for entry" do
      annotation = create(:annotation)
      EntryAnnotation.create!(entry: entry, annotation: annotation)
      get "/api/annotations/#{entry.id}", headers: auth_headers
      expect(response).to have_http_status(:success)
      json = json_response
      expect(json.length).to eq(1)
    end
  end

  describe "POST /api/annotations/:entry" do
    it "creates an annotation" do
      post "/api/annotations/#{entry.id}", params: {
        text: [ "Annotation text" ],
        quote: [ "Quoted text" ],
        ranges: [ "range1" ]
      }, headers: auth_headers

      expect(response).to have_http_status(:success)
      json = json_response
      expect(json["text"]).to eq([ "Annotation text" ])
      expect(entry.annotations.count).to eq(1)
    end
  end

  describe "PUT /api/annotations/:annotation" do
    it "updates an annotation" do
      annotation = create(:annotation)
      EntryAnnotation.create!(entry: entry, annotation: annotation)
      put "/api/annotations/#{annotation.id}", params: {
        text: [ "Updated text" ]
      }, headers: auth_headers

      expect(response).to have_http_status(:success)
      annotation.reload
      expect(annotation.text).to eq([ "Updated text" ])
    end
  end

  describe "DELETE /api/annotations/:annotation" do
    it "deletes an annotation" do
      annotation = create(:annotation)
      EntryAnnotation.create!(entry: entry, annotation: annotation)
      delete "/api/annotations/#{annotation.id}", headers: auth_headers
      expect(response).to have_http_status(:success)
      expect(Annotation.find_by(id: annotation.id)).to be_nil
    end
  end
end
