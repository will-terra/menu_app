require 'rails_helper'

RSpec.describe MenuItem, type: :model do
  # Tests that a MenuItem must belong to a Menu
  # This validates the association defined in the model
  it { should belong_to(:menu) }
  
  # Tests that a MenuItem must have a name
  # This validates the presence validation defined in the model
  it { should validate_presence_of(:name) }
  
  # Tests that price must be greater than or equal to 0 if provided
  # This validates the numericality validation defined in the model
  # allow_nil means the validation only applies if a price is given
  it { should validate_numericality_of(:price).is_greater_than_or_equal_to(0).allow_nil }
end
