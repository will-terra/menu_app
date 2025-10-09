FactoryBot.define do
  factory :menu_item do
    name { "Eggs Benedict" }
    description { "Poached eggs with hollandaise sauce" }
    price { 12.99 }
    # No more direct association with Menu in Level 2
    # Items are associated through menu_entries
  end
end
