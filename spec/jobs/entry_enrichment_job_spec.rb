require "rails_helper"

RSpec.describe EntryEnrichmentJob, type: :job do
  let(:user) { create(:user) }
  let(:entry) { create(:entry, user: user, url: "https://example.com/article", content: nil) }
  let(:enrichment_data) do
    {
      title: "Example Article",
      content: "<p>Article content here</p>",
      language: "en",
      published_at: Time.parse("2025-04-08T07:25:01+00:00"),
      authors: "John Doe",
      origin_url: entry.url,
      reading_time: 1
    }
  end

  describe "#perform" do
    context "when entry exists and content is nil" do
      let(:service_instance) { instance_double(EntryEnrichmentService) }

      before do
        allow(EntryEnrichmentService).to receive(:new).with(entry.url).and_return(service_instance)
        allow(service_instance).to receive(:call).and_return(enrichment_data)
      end

      it "enriches the entry with data from graby-web" do
        described_class.new.perform(entry.id)

        entry.reload
        expect(entry.title).to eq("Example Article")
        expect(entry.content).to eq("<p>Article content here</p>")
        expect(entry.language).to eq("en")
        expect(entry.authors).to eq("John Doe")
        expect(entry.origin_url).to eq(entry.url)
        expect(entry.published_at).to eq(Time.parse("2025-04-08T07:25:01+00:00"))
        expect(entry.reading_time).to be >= 1
      end
    end

    context "when entry already has content" do
      let(:entry_with_content) { create(:entry, user: user, url: "https://example.com/article", content: "Existing content") }

      it "does not enrich the entry" do
        expect(EntryEnrichmentService).not_to receive(:new)

        described_class.new.perform(entry_with_content.id)

        entry_with_content.reload
        expect(entry_with_content.content).to eq("Existing content")
      end
    end

    context "when entry does not exist" do
      it "does not raise error" do
        expect {
          described_class.new.perform(99999)
        }.not_to raise_error
      end
    end

    context "when enrichment service raises error" do
      let(:service_instance) { instance_double(EntryEnrichmentService) }

      before do
        allow(EntryEnrichmentService).to receive(:new).with(entry.url).and_return(service_instance)
        allow(service_instance).to receive(:call).and_raise(EntryEnrichmentService::EnrichmentError, "Service unavailable")
      end

      it "logs the error and does not update entry" do
        expect(Rails.logger).to receive(:error).with(/EntryEnrichmentJob failed for entry #{entry.id}/)

        described_class.new.perform(entry.id)

        entry.reload
        expect(entry.content).to be_nil
      end
    end
  end
end
