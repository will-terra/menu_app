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
  # This validates the uniqueness validation defined in the model
  describe "uniqueness validation" do
    subject { build(:menu_item) }
    it { should validate_uniqueness_of(:name).case_insensitive }
  end
end
