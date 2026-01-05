require "rails_helper"

RSpec.describe EntryEnrichmentService, type: :service do
  let(:url) { "https://example.com/article" }
  let(:service) { described_class.new(url) }

  describe "#call" do
    let(:graby_host) { "localhost:8080" }
    let(:response_body) do
      {
        "url" => url,
        "title" => "Example Article",
        "content" => "<p>Article content here</p>",
        "language" => "en",
        "published_at" => "2025-04-08T07:25:01+00:00",
        "authors" => "John Doe",
        "origin_url" => url
      }.to_json
    end

    before do
      allow(ENV).to receive(:fetch).with("GRABY_WEB_HOST", "localhost:8080").and_return(graby_host)
    end

    context "when graby-web returns successful response" do
      before do
        stub_request(:get, "http://#{graby_host}/extract_from_url")
          .with(query: { url: url })
          .to_return(status: 200, body: response_body, headers: { "Content-Type" => "application/json" })
      end

      it "returns enriched data" do
        result = service.call

        expect(result[:title]).to eq("Example Article")
        expect(result[:content]).to eq("<p>Article content here</p>")
        expect(result[:language]).to eq("en")
        expect(result[:authors]).to eq("John Doe")
        expect(result[:origin_url]).to eq(url)
        expect(result[:published_at]).to be_a(Time)
        expect(result[:reading_time]).to be_a(Integer)
        expect(result[:reading_time]).to be >= 1
      end

      it "parses published_at correctly" do
        result = service.call
        expect(result[:published_at]).to eq(Time.parse("2025-04-08T07:25:01+00:00"))
      end

      it "handles nil published_at" do
        response_without_date = {
          "url" => url,
          "title" => "Example Article",
          "content" => "<p>Article content here</p>",
          "language" => "en",
          "published_at" => nil,
          "authors" => "John Doe",
          "origin_url" => url
        }.to_json

        stub_request(:get, "http://#{graby_host}/extract_from_url")
          .with(query: { url: url })
          .to_return(status: 200, body: response_without_date, headers: { "Content-Type" => "application/json" })

        result = service.call
        expect(result[:published_at]).to be_nil
      end

      it "calculates reading_time for content with many words" do
        long_content = "<p>#{('word ' * 500).strip}</p>"
        response_with_long_content = {
          "url" => url,
          "title" => "Long Article",
          "content" => long_content,
          "language" => "en",
          "published_at" => nil,
          "authors" => "John Doe",
          "origin_url" => url
        }.to_json

        stub_request(:get, "http://#{graby_host}/extract_from_url")
          .with(query: { url: url })
          .to_return(status: 200, body: response_with_long_content, headers: { "Content-Type" => "application/json" })

        result = service.call
        expect(result[:reading_time]).to be >= 2
      end

      it "returns reading_time of 0 for blank content" do
        response_with_blank_content = {
          "url" => url,
          "title" => "Empty Article",
          "content" => "",
          "language" => "en",
          "published_at" => nil,
          "authors" => "John Doe",
          "origin_url" => url
        }.to_json

        stub_request(:get, "http://#{graby_host}/extract_from_url")
          .with(query: { url: url })
          .to_return(status: 200, body: response_with_blank_content, headers: { "Content-Type" => "application/json" })

        result = service.call
        expect(result[:reading_time]).to eq(0)
      end

      it "returns reading_time of 0 for nil content" do
        response_with_nil_content = {
          "url" => url,
          "title" => "Empty Article",
          "content" => nil,
          "language" => "en",
          "published_at" => nil,
          "authors" => "John Doe",
          "origin_url" => url
        }.to_json

        stub_request(:get, "http://#{graby_host}/extract_from_url")
          .with(query: { url: url })
          .to_return(status: 200, body: response_with_nil_content, headers: { "Content-Type" => "application/json" })

        result = service.call
        expect(result[:reading_time]).to eq(0)
      end
    end

    context "when graby-web returns HTTP error" do
      before do
        stub_request(:get, "http://#{graby_host}/extract_from_url")
          .with(query: { url: url })
          .to_return(status: 500, body: "Internal Server Error")
      end

      it "raises EnrichmentError" do
        expect {
          service.call
        }.to raise_error(EntryEnrichmentService::EnrichmentError, /HTTP error: 500/)
      end
    end

    context "when graby-web is unreachable" do
      before do
        stub_request(:get, "http://#{graby_host}/extract_from_url")
          .with(query: { url: url })
          .to_raise(Errno::ECONNREFUSED.new("Connection refused"))
      end

      it "raises EnrichmentError" do
        expect {
          service.call
        }.to raise_error(EntryEnrichmentService::EnrichmentError, /Connection error/)
      end
    end

    context "when graby-web times out" do
      before do
        stub_request(:get, "http://#{graby_host}/extract_from_url")
          .with(query: { url: url })
          .to_timeout
      end

      it "raises EnrichmentError" do
        expect {
          service.call
        }.to raise_error(EntryEnrichmentService::EnrichmentError, /Timeout error/)
      end
    end

    context "when graby-web returns invalid JSON" do
      before do
        stub_request(:get, "http://#{graby_host}/extract_from_url")
          .with(query: { url: url })
          .to_return(status: 200, body: "invalid json", headers: { "Content-Type" => "application/json" })
      end

      it "raises EnrichmentError" do
        expect {
          service.call
        }.to raise_error(EntryEnrichmentService::EnrichmentError, /Invalid JSON response/)
      end
    end

    context "when using custom graby-web host" do
      let(:custom_host) { "graby-web:80" }

      before do
        allow(ENV).to receive(:fetch).with("GRABY_WEB_HOST", "localhost:8080").and_return(custom_host)
        stub_request(:get, "http://#{custom_host}/extract_from_url")
          .with(query: { url: url })
          .to_return(status: 200, body: response_body, headers: { "Content-Type" => "application/json" })
      end

      it "uses the custom host" do
        service = described_class.new(url)
        result = service.call
        expect(result[:title]).to eq("Example Article")
      end
    end
  end
end
