require 'rails_helper'

# This spec uses RSpec and Shoulda Matchers to test the Menu model's validations and associations.
# Shoulda Matchers provides a concise, readable syntax for testing common Rails model features.
RSpec.describe Menu, type: :model do
  # Tests that a Menu must belong to a Restaurant
  # This validates the belongs_to association defined in the Menu model
  it { should belong_to(:restaurant) }

  # Tests that a Menu must have a name
  # This validates the presence validation defined in the Menu model
  it { should validate_presence_of(:name) }

  # Tests that Menu has many menu_entries with a dependent destroy relationship
  # This validates that when a menu is deleted, its menu entries are also deleted
  it { should have_many(:menu_entries).dependent(:destroy) }

  # Tests that Menu has many menu_items through menu_entries
  # This validates the many-to-many relationship between Menu and MenuItem
  it { should have_many(:menu_items).through(:menu_entries) }
end
