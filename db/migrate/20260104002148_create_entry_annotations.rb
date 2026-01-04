class CreateEntryAnnotations < ActiveRecord::Migration[8.1]
  def change
    create_table :entry_annotations do |t|
      t.timestamps
    end
  end
end
