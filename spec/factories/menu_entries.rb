FactoryBot.define do
  factory :menu_entry do
    association :menu
    association :menu_item
  end
end
