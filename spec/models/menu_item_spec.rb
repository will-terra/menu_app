require 'rails_helper'

# This spec tests the MenuItem model, which represents the items available to be added to menus
RSpec.describe MenuItem, type: :model do
  # Tests that a MenuItem has many menu entries (menu_entries) with cascade deletion
  # This validates that when an item is deleted, all its menu entries are also removed
  it { should have_many(:menu_entries).dependent(:destroy) }

  # Tests that a MenuItem has many menus through the junction table menu_entries
  # This validates the many-to-many relationship between items and menus
  it { should have_many(:menus).through(:menu_entries) }

  # Tests that a MenuItem must have a name
  # This validates the mandatory nature of the name field for each menu item
  it { should validate_presence_of(:name) }

  # Tests that the normalized name of a MenuItem must be unique
  # This prevents items with duplicate names, even with formatting differences
  # This group tests the uniqueness validation of the normalized name
  describe "name uniqueness validation" do
    # Tests that items with the same normalized name (even after removing spaces and capitalization) are considered duplicates
    it "validates that items with the same normalized name are not valid" do
      # Create the first menu item with a normally formatted name
      create(:menu_item, name: "Eggs Benedict")

      # Try to create another item with the same name but different formatting (lowercase and extra space)
      menu_item2 = build(:menu_item, name: "eggs benedict ")

      # The second item should not be valid, as after normalization the names are the same
      expect(menu_item2).not_to be_valid
      expect(menu_item2.errors[:name_normalized]).to include("has already been taken")
    end
  end
end
