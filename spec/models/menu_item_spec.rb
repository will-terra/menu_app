require 'rails_helper'

# This spec tests the MenuItem model, which represents the items available in menus
RSpec.describe MenuItem, type: :model do
  # Tests that a MenuItem belongs to a menu
  # This validates that each menu item must be associated with an existing menu
  it { should belong_to(:menu) }

  # Tests that a MenuItem must have a name
  # This validates the mandatory nature of the name field for each menu item
  it { should validate_presence_of(:name) }

  # Tests name uniqueness within the scope of a menu
  # This prevents duplicate items within the same menu, but allows same names across different menus
  describe "name uniqueness validation" do
    let(:restaurant) { create(:restaurant) }
    let(:lunch_menu) { create(:menu, restaurant: restaurant, name: 'lunch') }
    let(:dinner_menu) { create(:menu, restaurant: restaurant, name: 'dinner') }

    # Tests that items with the same name in the same menu are not valid
    it "validates that items with the same name in the same menu are not valid" do
      # Create the first menu item in lunch menu
      create(:menu_item, name: "Burger", menu: lunch_menu)

      # Try to create another item with the same name in the same menu
      menu_item2 = build(:menu_item, name: "Burger", menu: lunch_menu)

      # The second item should not be valid
      expect(menu_item2).not_to be_valid
      expect(menu_item2.errors[:name]).to include("has already been taken")
    end

    # Tests that items with the same name in different menus are valid
    it "allows items with the same name in different menus" do
      # Create a menu item in lunch menu
      create(:menu_item, name: "Burger", menu: lunch_menu)

      # Create another item with the same name in dinner menu
      menu_item2 = build(:menu_item, name: "Burger", menu: dinner_menu)

      # The second item should be valid since it's in a different menu
      expect(menu_item2).to be_valid
    end
  end
end
