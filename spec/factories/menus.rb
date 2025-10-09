FactoryBot.define do
  factory :menu do
    name { "Breakfast" }
    description { "Morning menu" }
    association :restaurant
  end
end
