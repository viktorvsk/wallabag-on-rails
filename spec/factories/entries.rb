FactoryBot.define do
  factory :entry do
    association :user
    url { Faker::Internet.url }
    title { Faker::Lorem.sentence }
    content { Faker::Lorem.paragraphs(number: 3).join("\n\n") }
    language { "en" }
    authors { Faker::Name.name }
    archived { false }
    starred { false }
    public { false }
    published_at { Faker::Time.between(from: 1.year.ago, to: Time.current) }

    trait :archived do
      archived { true }
    end

    trait :starred do
      starred { true }
    end

    trait :public do
      public { true }
      public_uid { SecureRandom.hex(16) }
    end
  end
end
