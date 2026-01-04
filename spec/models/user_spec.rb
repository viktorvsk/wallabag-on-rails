require "rails_helper"

RSpec.describe User, type: :model do
  describe "validations" do
    subject { build(:user) }

    it { should validate_presence_of(:username) }
    it { should validate_uniqueness_of(:username) }
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email) }
  end

  describe "associations" do
    it { should have_many(:entries).dependent(:destroy) }
    it { should have_many(:tagging_rules).dependent(:destroy) }
  end

  describe "has_secure_password" do
    it "has a password digest" do
      user = build(:user, password: "password123")
      expect(user.password_digest).to be_present
    end
  end
end
