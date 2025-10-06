FactoryBot.define do
  factory :menu_item do
    menu { nil }
    name { "MyString" }
    description { "MyText" }
    price { "9.99" }
  end
end
