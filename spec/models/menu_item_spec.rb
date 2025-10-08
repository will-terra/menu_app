require 'rails_helper'

RSpec.describe MenuItem, type: :model do
  # Tests that a MenuItem has many menu_entries
  # This validates the association defined in the model
  it { should have_many(:menu_entries).dependent(:destroy) }

  # Tests that a MenuItem has many menus through menu_entries
  # This validates the association defined in the model
  it { should have_many(:menus).through(:menu_entries) }

  # Tests that a MenuItem must have a name
  # This validates the presence validation defined in the model
  it { should validate_presence_of(:name) }

  # Tests that a MenuItem name must be unique (case insensitive)
  # This validates the uniqueness validation through name_normalized
  describe "name uniqueness validation" do
    it "validates that items with the same normalized name are not valid" do
      # Create first menu item
      create(:menu_item, name: "Eggs Benedict")
      # Try to create another menu item with the same name but different casing/spacing
      menu_item2 = build(:menu_item, name: "eggs benedict ")
      
      expect(menu_item2).not_to be_valid
      expect(menu_item2.errors[:name_normalized]).to include("has already been taken")
    end
  end
end
