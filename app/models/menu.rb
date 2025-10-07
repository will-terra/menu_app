class Menu < ApplicationRecord
    belongs_to :restaurant
      has_many :menu_entries, dependent: :destroy
  has_many :menu_items, dependent: :destroy

  validates :name, presence: true
end
