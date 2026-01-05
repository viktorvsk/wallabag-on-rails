FactoryBot.define do
  factory :tag do
    label { "#{Faker::Lorem.word}-#{Faker::Lorem.word}-#{Faker::Lorem.word}-" }
  end
end
