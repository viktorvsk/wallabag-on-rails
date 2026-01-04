FactoryBot.define do
  factory :user do
    username { Faker::Internet.username }
    email { Faker::Internet.email }
    name { Faker::Name.name }
    password { "password123" }
  end
end
