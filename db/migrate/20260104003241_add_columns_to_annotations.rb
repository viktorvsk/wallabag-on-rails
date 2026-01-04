class AddColumnsToAnnotations < ActiveRecord::Migration[8.1]
  def change
    add_column :annotations, :text, :text
    add_column :annotations, :quote, :text
    add_column :annotations, :ranges, :text
  end
end
