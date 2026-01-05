require "rails_helper"

RSpec.describe Entry, type: :model do
  describe "validations" do
    subject { build(:entry) }

    it { should validate_presence_of(:url) }
    it { should validate_uniqueness_of(:url).scoped_to(:user_id) }
  end

  describe "associations" do
    it { should belong_to(:user) }
    it { should have_many(:entry_tags).dependent(:destroy) }
    it { should have_many(:tags).through(:entry_tags) }
    it { should have_many(:entry_annotations).dependent(:destroy) }
    it { should have_many(:annotations).through(:entry_annotations) }
  end

  describe "#hash_url" do
    it "generates SHA1 hash of URL" do
      entry = build(:entry, url: "https://example.com/article")
      expected_hash = Digest::SHA1.hexdigest("https://example.com/article")
      expect(entry.hash_url).to eq(expected_hash)
    end
  end

  describe "#domain_name" do
    it "extracts domain from URL" do
      entry = build(:entry, url: "https://example.com/article")
      expect(entry.domain_name).to eq("example.com")
    end

    it "returns nil for invalid URL" do
      entry = build(:entry, url: "not-a-url")
      expect(entry.domain_name).to be_nil
    end
  end

  describe "#generate_public_uid" do
    it "generates unique public UID" do
      entry = build(:entry, public: true)
      entry.generate_public_uid
      expect(entry.public_uid).to be_present
      expect(entry.public_uid.length).to eq(32)
    end
  end

  describe "scopes" do
    let(:user) { create(:user) }
    let!(:archived_entry) { create(:entry, user: user, archived: true) }
    let!(:unarchived_entry) { create(:entry, user: user, archived: false) }
    let!(:starred_entry) { create(:entry, user: user, starred: true) }
    let!(:unstarred_entry) { create(:entry, user: user, starred: false) }

    it "filters archived entries" do
      expect(Entry.archived).to include(archived_entry)
      expect(Entry.archived).not_to include(unarchived_entry)
    end

    it "filters starred entries" do
      expect(Entry.starred).to include(starred_entry)
      expect(Entry.starred).not_to include(unstarred_entry)
    end
  end

  describe "reading_time calculation" do
    let(:user) { create(:user) }

    it "calculates reading_time when content is set" do
      entry = create(:entry, user: user, content: "<p>#{('word ' * 250).strip}</p>")
      expect(entry.reading_time).to be >= 1
    end

    it "sets reading_time to 0 for blank content" do
      entry = create(:entry, user: user, content: "")
      expect(entry.reading_time).to eq(0)
    end

    it "sets reading_time to 0 for nil content" do
      entry = create(:entry, user: user, content: nil)
      expect(entry.reading_time).to eq(0)
    end

    it "recalculates reading_time when content changes" do
      entry = create(:entry, user: user, content: "<p>Short content</p>")
      initial_reading_time = entry.reading_time

      entry.update!(content: "<p>#{('word ' * 500).strip}</p>")
      expect(entry.reading_time).to be > initial_reading_time
    end

    it "strips HTML tags before calculating reading_time" do
      entry = create(:entry, user: user, content: "<p><strong>This</strong> is a <em>test</em> with many words repeated many times.</p>")
      expect(entry.reading_time).to be >= 1
    end
  end
end
