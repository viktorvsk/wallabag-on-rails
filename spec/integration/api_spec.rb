require "swagger_helper"

RSpec.describe "Wallabag API", type: :request do
  path "/oauth/v2/token" do
    post "Get OAuth2 Token" do
      tags "OAuth"
      consumes "application/x-www-form-urlencoded"
      produces "application/json"
      security []

      parameter name: :grant_type, in: :formData, type: :string, required: true,
                enum: [ "password", "refresh_token" ],
                description: "Grant type"
      parameter name: :client_id, in: :formData, type: :string, required: true,
                description: "Client ID"
      parameter name: :client_secret, in: :formData, type: :string, required: true,
                description: "Client secret"
      parameter name: :username, in: :formData, type: :string, required: false,
                description: "Username (required for password grant)"
      parameter name: :password, in: :formData, type: :string, required: false,
                description: "Password (required for password grant)"
      parameter name: :refresh_token, in: :formData, type: :string, required: false,
                description: "Refresh token (required for refresh_token grant)"

      response "200", "Token response" do
        let(:user) { create(:user, username: "testuser", password: "password123") }
        let(:client) { create(:oauth_client, user: user) }
        let(:grant_type) { "password" }
        let(:client_id) { client.client_id }
        let(:client_secret) { client.client_secret }
        let(:username) { "testuser" }
        let(:password) { "password123" }
        let(:refresh_token) { nil }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["access_token"]).to be_present
          expect(data["refresh_token"]).to be_present
          expect(data["token_type"]).to eq("Bearer")
          expect(data["expires_in"]).to be_present
        end
      end

      response "200", "Refresh token response" do
        let(:user) { create(:user) }
        let(:client) { create(:oauth_client, user: user) }
        let(:refresh_token_value) { OAuthTokenService.generate_refresh_token(user, client) }
        let(:grant_type) { "refresh_token" }
        let(:client_id) { client.client_id }
        let(:client_secret) { client.client_secret }
        let(:username) { nil }
        let(:password) { nil }
        let(:refresh_token) { refresh_token_value }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["access_token"]).to be_present
          expect(data["token_type"]).to eq("Bearer")
        end
      end
    end
  end

  path "/api/info" do
    get "Retrieve information about the running wallabag application" do
      tags "Information"
      produces "application/json"
      security []

      response "200", "Returned when successful" do
        schema type: :object,
               properties: {
                 appname: { type: :string, example: "wallabag" },
                 version: { type: :string, example: "2.5.2" },
                 allowed_registration: { type: :boolean }
               }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["appname"]).to eq("wallabag")
        end
      end
    end
  end

  path "/api/version" do
    get "Retrieve version number" do
      tags "Information"
      produces "application/json"
      deprecated true
      security []

      response "200", "Returned when successful" do
        schema type: :string, example: "2.5.2"

        run_test!
      end
    end
  end

  path "/api/user" do
    get "Retrieve current logged in user informations" do
      tags "User"
      produces "application/json"
      security [ Bearer: [] ]

      response "200", "Returned when successful" do
        schema type: :object,
               properties: {
                 id: { type: :integer, example: 12 },
                 username: { type: :string, example: "wallabag" },
                 email: { type: :string, example: "wallabag@wallabag.io" },
                 name: { type: :string, example: "Walla Baggger" },
                 created_at: { type: :string, example: "2023-06-27T19:25:44+0000" },
                 updated_at: { type: :string, example: "2023-06-27T19:37:30+0000" }
               }

        let(:Authorization) { "Bearer test-token" }
        run_test!
      end
    end

    put "Register an user and create a client" do
      tags "User"
      consumes "application/json"
      produces "application/json"
      security [ Bearer: [] ]

      parameter name: :user, in: :body, schema: {
        type: :object,
        required: [ "username", "password", "email" ],
        properties: {
          username: { type: :string, example: "wallabag" },
          password: { type: :string, example: "hidden_value" },
          email: { type: :string, example: "wallabag@wallabag.io" },
          client_name: { type: :string, example: "Fancy App" }
        }
      }

      response "201", "Returned when successful" do
        schema type: :object,
               properties: {
                 id: { type: :integer },
                 username: { type: :string },
                 email: { type: :string },
                 name: { type: :string },
                 created_at: { type: :string },
                 updated_at: { type: :string },
                 default_client: {
                   type: :object,
                   properties: {
                     client_id: { type: :string },
                     client_secret: { type: :string },
                     name: { type: :string }
                   }
                 }
               }

        let(:Authorization) { "Bearer test-token" }
        let(:user) { { username: "testuser", email: "test@example.com", password: "password123" } }
        run_test!
      end

      response "403", "Server doesn't allow registrations" do
        let(:Authorization) { "Bearer test-token" }
        let(:user) { { username: "testuser", email: "test@example.com", password: "password123" } }
        before do
          Rails.application.config.allow_registration = false
        end
        after do
          Rails.application.config.allow_registration = true
        end
        run_test!
      end
    end
  end

  path "/api/config" do
    get "Retrieve configuration for current user" do
      tags "Config"
      produces "application/json"
      security [ Bearer: [] ]

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        run_test!
      end
    end
  end

  path "/api/entries" do
    get "Retrieve all entries. It could be filtered by many options" do
      tags "Entries"
      produces "application/json"
      security [ Bearer: [] ]

      parameter name: :archive, in: :query, type: :integer, enum: [ 1, 0 ], default: 0,
                description: "filter by archived status. all entries by default."
      parameter name: :starred, in: :query, type: :integer, enum: [ 1, 0 ], default: 0,
                description: "filter by starred status. all entries by default"
      parameter name: :sort, in: :query, type: :string, enum: [ "created", "updated", "archived" ],
                default: "created", description: "sort entries by date."
      parameter name: :order, in: :query, type: :string, enum: [ "asc", "desc" ], default: "desc",
                description: "order of sort."
      parameter name: "page", in: :query, type: :integer, default: 1, description: "what page you want."
      parameter name: :perPage, in: :query, type: :integer, default: 30,
                description: "results per page."
      parameter name: "tags", in: :query, type: :string, description: "a comma-seperated list of tags url encoded. Will returns entries that matches ALL tags."
      parameter name: :since, in: :query, type: :integer, default: 0,
                description: "The timestamp since when you want entries updated."
      parameter name: :public, in: :query, type: :integer, enum: [ 1, 0 ], default: 0,
                description: "filter by entries with a public link. all entries by default"
      parameter name: :detail, in: :query, type: :string, enum: [ "metadata", "full" ], default: "full",
                description: "include content field if 'full'. 'full' by default for backward compatibility."
      parameter name: :domain_name, in: :query, type: :string,
                description: "filter entries with the given domain name"

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:archive) { nil }
        let(:starred) { nil }
        let("page") { nil }
        let(:perPage) { nil }
        let("tags") { nil }
        let(:since) { nil }
        let("public") { nil }
        let(:detail) { nil }
        let(:domain_name) { nil }
        let(:sort) { nil }
        let(:order) { nil }
        run_test!
      end
    end

    post "Create an entry" do
      tags "Entries"
      consumes "application/json"
      produces "application/json"
      security [ Bearer: [] ]

      parameter name: :url, in: :query, type: :string, required: true,
                description: "Url for the entry.", example: "http://www.test.com/article.html"
      parameter name: :title, in: :query, type: :string,
                description: "Optional, we'll get the title from the page."
      parameter name: "tags", in: :query, type: :string,
                description: "a comma-separated list of tags.", example: "tag1,tag2,tag3"
      parameter name: :archive, in: :query, type: :integer, enum: [ 1, 0 ], default: 0,
                description: "entry already archived"
      parameter name: :starred, in: :query, type: :integer, enum: [ 1, 0 ], default: 0,
                description: "entry already starred"
      parameter name: :content, in: :query, type: :string, description: "Content of the entry"
      parameter name: :language, in: :query, type: :string, description: "Language of the entry"
      parameter name: :preview_picture, in: :query, type: :string,
                description: "Preview picture of the entry"
      parameter name: :published_at, in: :query, type: :string,
                description: "Published date of the entry",
                format: "YYYY-MM-DDTHH:II:SS+TZ or a timestamp (integer)"
      parameter name: :authors, in: :query, type: :string,
                description: "Authors of the entry", example: "Name Firstname,author2,author3"
      parameter name: :public, in: :query, type: :integer, enum: [ 1, 0 ], default: 0,
                description: "will generate a public link for the entry"
      parameter name: :origin_url, in: :query, type: :string,
                description: "Origin url for the entry (from where you found it).",
                example: "http://www.test.com/article.html"

      response "201", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:url) { "https://example.com/article" }
        let(:title) { nil }
        let("tags") { nil }
        let(:archive) { nil }
        let(:starred) { nil }
        let(:content) { nil }
        let(:language) { nil }
        let(:preview_picture) { nil }
        let(:published_at) { nil }
        let(:authors) { nil }
        let("public") { nil }
        let(:origin_url) { nil }
        run_test!
      end
    end
  end

  path "/api/entries/{entry}" do
    parameter name: :entry, in: :path, type: :integer, required: true, description: "The entry ID",
              schema: { type: :integer, pattern: "\\w+" }

    get "Retrieve a single entry" do
      tags "Entries"
      produces "application/json"
      security [ Bearer: [] ]

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:entry) { create(:entry).id }
        run_test!
      end
    end

    patch "Change several properties of an entry" do
      tags "Entries"
      consumes "application/json"
      produces "application/json"
      security [ Bearer: [] ]

      parameter name: :title, in: :query, type: :string
      parameter name: "tags", in: :query, type: :string,
                description: "a comma-separated list of tags.", example: "tag1,tag2,tag3"
      parameter name: :archive, in: :query, type: :integer, enum: [ 1, 0 ], default: 0,
                description: "archived the entry."
      parameter name: :starred, in: :query, type: :integer, enum: [ 1, 0 ], default: 0,
                description: "starred the entry."
      parameter name: :content, in: :query, type: :string, description: "Content of the entry"
      parameter name: :language, in: :query, type: :string, description: "Language of the entry"
      parameter name: :preview_picture, in: :query, type: :string,
                description: "Preview picture of the entry"
      parameter name: :published_at, in: :query, type: :string,
                description: "Published date of the entry",
                format: "YYYY-MM-DDTHH:II:SS+TZ or a timestamp"
      parameter name: :authors, in: :query, type: :string,
                description: "Authors of the entry", example: "Name Firstname,author2,author3"
      parameter name: :public, in: :query, type: :integer, enum: [ 1, 0 ], default: 0,
                description: "will generate a public link for the entry"
      parameter name: :origin_url, in: :query, type: :string,
                description: "Origin url for the entry (from where you found it).",
                example: "http://www.test.com/article.html"

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:entry) { create(:entry).id }
        let(:title) { "Updated Title" }
        let("tags") { nil }
        let(:archive) { nil }
        let(:starred) { nil }
        let(:content) { nil }
        let(:language) { nil }
        let(:preview_picture) { nil }
        let(:published_at) { nil }
        let(:authors) { nil }
        let("public") { nil }
        let(:origin_url) { nil }
        run_test!
      end
    end

    delete "Delete permanently an entry" do
      tags "Entries"
      produces "application/json"
      security [ Bearer: [] ]

      parameter name: "expect", in: :query, type: :string, enum: [ "id", "entry" ], default: "entry",
                description: "Only returns the id instead of the deleted entry's full entity if 'id' is specified."

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:entry) { create(:entry).id }
        let("expect") { "entry" }
        run_test!
      end
    end
  end

  path "/api/entries/exists" do
    get "Check if an entry exist by url" do
      tags "Entries"
      produces "application/json"
      security [ Bearer: [] ]

      parameter name: "return_id", in: :query, type: :string, enum: [ "1", "0" ], default: "0",
                description: "Set 1 if you want to retrieve ID in case entry(ies) exists, 0 by default"
      parameter name: :url, in: :query, type: :string,
                description: "DEPRECATED, use hashed_url instead. An url"
      parameter name: :urls, in: :query, type: :string,
                description: "DEPRECATED, use hashed_urls instead. An array of urls (?urls[]=http...&urls[]=http...)"
      parameter name: :hashed_url, in: :query, type: :string,
                description: "Hashed url using SHA1 to check if it exists. A hashed url"
      parameter name: :hashed_urls, in: :query, type: :string,
                description: "An array of hashed urls using SHA1 to check if they exist. An array of hashed urls (?hashed_urls[]=xxx...&hashed_urls[]=xxx...)"

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:url) { "https://example.com/article" }
        let("return_id") { "0" }
        let(:urls) { nil }
        let(:hashed_url) { nil }
        let(:hashed_urls) { nil }
        run_test!
      end
    end
  end

  path "/api/search" do
    get "Search all entries by term" do
      tags "Search"
      produces "application/json"
      security [ Bearer: [] ]

      parameter name: :term, in: :query, type: :string, description: "Any query term"
      parameter name: "page", in: :query, type: :integer, default: 1, description: "what page you want."
      parameter name: :perPage, in: :query, type: :integer, default: 30,
                description: "results per page."

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:term) { "test" }
        let("page") { 1 }
        let(:perPage) { 30 }
        run_test!
      end
    end
  end

  path "/api/tags" do
    get "Retrieve all tags" do
      tags "Tags"
      produces "application/json"
      security [ Bearer: [] ]

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        run_test!
      end
    end
  end

  path "/api/tags/{tag}" do
    parameter name: :tag, in: :path, type: :integer, required: true, description: "The tag",
              schema: { type: :integer, pattern: "\\w+" }

    delete "Permanently remove one tag from every entry by passing the Tag ID" do
      tags "Tags"
      produces "application/json"
      security [ Bearer: [] ]

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:tag) { create(:tag).id }
        run_test!
      end
    end
  end

  path "/api/annotations/{entry}" do
    parameter name: :entry, in: :path, type: :integer, required: true, description: "The entry ID",
              schema: { type: :integer, pattern: "\\w+" }

    get "Retrieve annotations for an entry" do
      tags "Annotations"
      produces "application/json"
      security [ Bearer: [] ]

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:entry) { create(:entry).id }
        run_test!
      end
    end

    post "Creates a new annotation" do
      tags "Annotations"
      consumes "application/json"
      produces "application/json"
      security [ Bearer: [] ]

      parameter name: :annotation, in: :body, schema: {
        type: :object,
        required: [ "text" ],
        properties: {
          ranges: {
            description: "The range array for the annotation",
            type: :array,
            items: { type: :string, pattern: "\\w+" }
          },
          quote: {
            description: "The annotated text",
            type: :array,
            items: { type: :string }
          },
          text: {
            description: "Content of annotation",
            type: :array,
            items: { type: :string }
          }
        }
      }

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:entry) { create(:entry).id }
        let(:annotation) { { text: [ "Annotation text" ] } }
        run_test!
      end
    end
  end

  path "/api/annotations/{annotation}" do
    parameter name: :annotation, in: :path, type: :string, required: true,
              description: "The annotation ID", schema: { type: :string, pattern: "\\w+" }

    put "Updates an annotation" do
      tags "Annotations"
      consumes "application/json"
      produces "application/json"
      security [ Bearer: [] ]

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:annotation) { create(:annotation).id.to_s }
        run_test!
      end
    end

    delete "Removes an annotation" do
      tags "Annotations"
      produces "application/json"
      security [ Bearer: [] ]

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        let(:annotation) { create(:annotation).id.to_s }
        run_test!
      end
    end
  end

  path "/api/taggingrule/export" do
    get "Export all tagging rules as a json file" do
      tags "TaggingRule"
      produces "application/json"
      security [ Bearer: [] ]

      response "200", "Returned when successful" do
        let(:Authorization) { "Bearer test-token" }
        run_test!
      end
    end
  end
end
