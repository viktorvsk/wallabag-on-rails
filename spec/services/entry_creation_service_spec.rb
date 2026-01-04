require "rails_helper"

RSpec.describe EntryCreationService, type: :service do
  let(:user) { create(:user) }
  let(:params) do
    {
      url: "https://example.com/article",
      title: "Test Article",
      content: nil,
      tags: nil
    }
  end

  describe "#call" do
    context "when content is nil" do
      it "schedules EntryEnrichmentJob" do
        expect(EntryEnrichmentJob).to receive(:perform_later).with(instance_of(Integer))

        service = described_class.new(user, params)
        entry = service.call

        expect(entry).to be_persisted
        expect(entry.content).to be_nil
      end
    end

    context "when content is blank" do
      let(:params_with_blank_content) do
        params.merge(content: "")
      end

      it "schedules EntryEnrichmentJob" do
        expect(EntryEnrichmentJob).to receive(:perform_later).with(instance_of(Integer))

        service = described_class.new(user, params_with_blank_content)
        entry = service.call

        expect(entry).to be_persisted
        expect(entry.content).to be_blank
      end
    end

    context "when content is present" do
      let(:params_with_content) do
        params.merge(content: "<p>Existing content</p>")
      end

      it "does not schedule EntryEnrichmentJob" do
        expect(EntryEnrichmentJob).not_to receive(:perform_later)

        service = described_class.new(user, params_with_content)
        entry = service.call

        expect(entry).to be_persisted
        expect(entry.content).to eq("<p>Existing content</p>")
      end
    end

    context "when tags are provided" do
      let(:params_with_tags) do
        params.merge(tags: "tag1,tag2")
      end

      it "adds tags to entry" do
        service = described_class.new(user, params_with_tags)
        entry = service.call

        expect(entry.tags.pluck(:label)).to contain_exactly("tag1", "tag2")
      end
    end

    context "when published_at is provided" do
      let(:params_with_date) do
        params.merge(published_at: "2025-04-08T07:25:01+00:00")
      end

      it "parses and sets published_at" do
        service = described_class.new(user, params_with_date)
        entry = service.call

        expect(entry.published_at).to eq(Time.parse("2025-04-08T07:25:01+00:00"))
      end
    end
  end
end
