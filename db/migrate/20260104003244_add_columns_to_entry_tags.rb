class AddColumnsToEntryTags < ActiveRecord::Migration[8.2]
  def change
    add_reference :entry_tags, :entry, null: false, foreign_key: true
    add_reference :entry_tags, :tag, null: false, foreign_key: true

    add_index :entry_tags, [ :entry_id, :tag_id ], unique: true
  end
end
