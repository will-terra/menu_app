require 'rails_helper'

# This spec tests the MenuEntry model, which represents the many-to-many relationship between menus and menu items
RSpec.describe MenuEntry, type: :model do
  # Tests that a MenuEntry belongs to a Menu (belongs_to relationship)
  # This validates that each menu entry must be associated with an existing menu
  it { should belong_to(:menu) }

  # Tests that a MenuEntry belongs to a MenuItem (belongs_to relationship)
  # This validates that each menu entry must be associated with an existing menu item
  it { should belong_to(:menu_item) }

  # Tests that a menu item can only be added once to a specific menu
  # This prevents duplication of items in the same menu
  describe "uniqueness validation" do
    subject { build(:menu_entry, menu: create(:menu), menu_item: create(:menu_item)) }
    it { should validate_uniqueness_of(:menu_id).scoped_to(:menu_item_id) }
  end

  # This group of tests verifies the behavior of adding items to menus
  describe "adding menu items to menus" do
    # Define reusable objects for the tests
    let(:menu) { create(:menu) }
    let(:menu_item) { create(:menu_item) }

    # Tests the success case: it should be possible to add an item to a menu
    it "allows a menu item to be added to a menu" do
      menu_entry = MenuEntry.new(menu: menu, menu_item: menu_item)
      expect(menu_entry).to be_valid
    end

    # Tests the error case: it should not be possible to add the same item twice to the same menu
    it "does not allow duplicate menu items in the same menu" do
      # Create the first menu entry
      create(:menu_entry, menu: menu, menu_item: menu_item)

      # Try to create a duplicate entry (same menu, same item)
      duplicate_entry = MenuEntry.new(menu: menu, menu_item: menu_item)
      expect(duplicate_entry).not_to be_valid
      expect(duplicate_entry.errors[:menu_id]).to include(/has already been taken/)
    end
  end
end
