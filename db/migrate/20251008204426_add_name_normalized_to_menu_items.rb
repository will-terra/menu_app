class AddNameNormalizedToMenuItems < ActiveRecord::Migration[8.0]
  def up
    add_column :menu_items, :name_normalized, :string
    
    # Popula o campo name_normalized para os registros existentes
    MenuItem.reset_column_information
    MenuItem.find_each do |menu_item|
      menu_item.update_column(:name_normalized, menu_item.name.strip.downcase.squeeze(' ')) if menu_item.name.present?
    end
    
    add_index :menu_items, :name_normalized, unique: true
  end
  
  def down
    remove_index :menu_items, :name_normalized
    remove_column :menu_items, :name_normalized
  end
end
