class AddMenuReferenceToMenuItems < ActiveRecord::Migration[8.0]
  def change
    # Add menu_id column without NOT NULL constraint first
    add_reference :menu_items, :menu, null: true, foreign_key: false

    # Migrate data from menu_entries to populate menu_id
    reversible do |dir|
      dir.up do
        execute <<-SQL
          UPDATE menu_items#{' '}
          SET menu_id = menu_entries.menu_id#{' '}
          FROM menu_entries#{' '}
          WHERE menu_items.id = menu_entries.menu_item_id
        SQL

        # Now add the NOT NULL constraint and foreign key
        change_column_null :menu_items, :menu_id, false
        add_foreign_key :menu_items, :menus
      end
    end

    # Add unique index to prevent duplicates within the same menu
    add_index :menu_items, [ :menu_id, :name ], unique: true
  end
end
