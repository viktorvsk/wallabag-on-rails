FactoryBot.define do
  factory :annotation do
    text { [ Faker::Lorem.sentence ] }
    quote { [ Faker::Lorem.paragraph ] }
    ranges { [ Faker::Lorem.word ] }
  end
end
