require 'rails_helper'

# This spec tests the Restaurant model, which represents establishments with menus
RSpec.describe Restaurant, type: :model do
  # Tests that a Restaurant has many menus with cascade deletion
  # When a restaurant is deleted, all its menus are also removed
  it { should have_many(:menus).dependent(:destroy) }

  # Tests that a Restaurant must have a name
  # Ensures that every restaurant is identified by a name
  it { should validate_presence_of(:name) }

  # Tests that Restaurant names must be unique
  # Does not allow two restaurants to have the same name in the system
  it { should validate_uniqueness_of(:name) }
end
