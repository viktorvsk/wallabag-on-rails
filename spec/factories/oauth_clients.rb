require "securerandom"

FactoryBot.define do
  factory :oauth_client do
    client_id { SecureRandom.hex(16) }
    client_secret { SecureRandom.hex(32) }
    name { Faker::App.name }
    user { nil }

    trait :with_user do
      user
    end
  end
end
