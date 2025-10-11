FactoryBot.define do
  factory :menu_item do
    sequence(:name) { |n| "Menu Item #{n}" }
    description { "A delicious menu item" }
    price { 12.99 }
    association :menu
  end
end
