require 'rails_helper'

RSpec.describe Restaurant, type: :model do
  # Tests that a Restaurant has many menus with a dependent destroy relationship
  # This validates that when a restaurant is deleted, its menus are also deleted
  it { should have_many(:menus).dependent(:destroy) }

  # Tests that a Restaurant must have a name
  # This validates the presence validation defined in the Restaurant model
  it { should validate_presence_of(:name) }

  # Tests that Restaurant names should be unique
  # This validates the uniqueness validation defined in the Restaurant model
  it { should validate_uniqueness_of(:name) }
end
