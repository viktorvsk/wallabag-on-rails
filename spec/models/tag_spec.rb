require "rails_helper"

RSpec.describe Tag, type: :model do
  describe "validations" do
    subject { build(:tag) }

    it { should validate_presence_of(:label) }
    it { should validate_uniqueness_of(:label) }
  end

  describe "associations" do
    it { should have_many(:entry_tags).dependent(:destroy) }
    it { should have_many(:entries).through(:entry_tags) }
  end
end
