class AddReadingTimeToEntries < ActiveRecord::Migration[8.1]
  def change
    add_column :entries, :reading_time, :integer, default: 0, null: false
  end
end
