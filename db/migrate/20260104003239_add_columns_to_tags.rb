class AddColumnsToTags < ActiveRecord::Migration[8.2]
  def change
    add_column :tags, :label, :string, null: false

    add_index :tags, :label, unique: true
  end
end
