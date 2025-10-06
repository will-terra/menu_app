FactoryBot.define do
  factory :menu_item do
    name { "Eggs Benedict" }
    description { "Poached eggs with hollandaise sauce" }
    price { 12.99 }
    association :menu
  end
end
