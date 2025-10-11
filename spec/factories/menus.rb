FactoryBot.define do
  factory :menu do
    sequence(:name) { |n| "Menu #{n}" }
    description { "Morning menu" }
    association :restaurant
  end
end
