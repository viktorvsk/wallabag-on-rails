require "rails_helper"

RSpec.describe Annotation, type: :model do
  describe "validations" do
    it { should validate_presence_of(:text) }
  end

  describe "associations" do
    it { should have_many(:entry_annotations).dependent(:destroy) }
    it { should have_many(:entries).through(:entry_annotations) }
  end

  describe "serialization" do
    it "serializes text as array" do
      annotation = create(:annotation, text: [ "text1", "text2" ])
      expect(annotation.text).to eq([ "text1", "text2" ])
    end

    it "serializes quote as array" do
      annotation = create(:annotation, quote: [ "quote1" ])
      expect(annotation.quote).to eq([ "quote1" ])
    end

    it "serializes ranges as array" do
      annotation = create(:annotation, ranges: [ "range1", "range2" ])
      expect(annotation.ranges).to eq([ "range1", "range2" ])
    end
  end
end
