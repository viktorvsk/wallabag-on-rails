FactoryBot.define do
  factory :tagging_rule do
    association :user
    rule { { pattern: Faker::Lorem.word, tag: Faker::Lorem.word } }
  end
end
