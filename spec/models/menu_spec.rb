require 'rails_helper'

# This spec tests the Menu model, which represents a restaurant's menus
# We use RSpec and Shoulda Matchers to test validations and model associations
RSpec.describe Menu, type: :model do
  # Tests that a Menu must belong to a Restaurant
  # This is a belongs_to relationship, making the association with a restaurant mandatory
  it { should belong_to(:restaurant) }

  # Tests that a Menu must have a name
  # This ensures that all menus have an identification
  it { should validate_presence_of(:name) }

  # Tests that Menu has many entries (menu_entries) with cascade deletion
  # When a menu is deleted, all its entries are also removed
  it { should have_many(:menu_entries).dependent(:destroy) }

  # Tests that Menu has many items (menu_items) through the junction table menu_entries
  # This is the many-to-many relationship between menus and menu items
  it { should have_many(:menu_items).through(:menu_entries) }
end
