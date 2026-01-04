class CreateEntryTags < ActiveRecord::Migration[8.1]
  def change
    create_table :entry_tags do |t|
      t.timestamps
    end
  end
end
