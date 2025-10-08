require 'rails_helper'

RSpec.describe MenuEntry, type: :model do
  # Tests that a MenuEntry belongs to a Menu
  # This validates the belongs_to association defined in the MenuEntry model
  it { should belong_to(:menu) }
  
  # Tests that a MenuEntry belongs to a MenuItem
  # This validates the belongs_to association defined in the MenuEntry model
  it { should belong_to(:menu_item) }
  
  # Tests that a MenuItem can only be added once to a Menu
  # This validates the uniqueness validation with scope defined in the MenuEntry model
  describe "uniqueness validation" do
    subject { build(:menu_entry, menu: create(:menu), menu_item: create(:menu_item)) }
    it { should validate_uniqueness_of(:menu_id).scoped_to(:menu_item_id) }
  end
  
  describe "adding menu items to menus" do
    let(:menu) { create(:menu) }
    let(:menu_item) { create(:menu_item) }
    
    it "allows a menu item to be added to a menu" do
      menu_entry = MenuEntry.new(menu: menu, menu_item: menu_item)
      expect(menu_entry).to be_valid
    end
    
    it "does not allow duplicate menu items in the same menu" do
      # Create first entry
      create(:menu_entry, menu: menu, menu_item: menu_item)
      
      # Try to create duplicate entry
      duplicate_entry = MenuEntry.new(menu: menu, menu_item: menu_item)
      expect(duplicate_entry).not_to be_valid
      expect(duplicate_entry.errors[:menu_id]).to include(/has already been taken/)
    end
  end
end
