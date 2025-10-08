class MenuItem < ApplicationRecord
  has_many :menu_entries, dependent: :destroy
  has_many :menus, through: :menu_entries

  validates :name, presence: true
  before_validation :normalize_name
  validates :name_normalized, uniqueness: { case_sensitive: false }

  def normalize_name
    self.name_normalized = name.strip.downcase.squeeze(' ') unless name.blank?
  end
end