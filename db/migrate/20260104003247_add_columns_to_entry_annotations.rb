class AddColumnsToEntryAnnotations < ActiveRecord::Migration[8.2]
  def change
    add_reference :entry_annotations, :entry, null: false, foreign_key: true
    add_reference :entry_annotations, :annotation, null: false, foreign_key: true

    add_index :entry_annotations, [ :entry_id, :annotation_id ], unique: true
  end
end
