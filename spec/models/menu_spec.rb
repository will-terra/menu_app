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

  # Tests that Menu has many menu items with cascade deletion
  # When a menu is deleted, all its menu items are also removed
  it { should have_many(:menu_items).dependent(:destroy) }
end
