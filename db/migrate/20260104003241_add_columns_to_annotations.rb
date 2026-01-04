class AddColumnsToAnnotations < ActiveRecord::Migration[8.2]
  def change
    add_column :annotations, :text, :text
    add_column :annotations, :quote, :text
    add_column :annotations, :ranges, :text
  end
end
