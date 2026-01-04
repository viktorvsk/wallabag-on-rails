class CreateAnnotations < ActiveRecord::Migration[8.2]
  def change
    create_table :annotations do |t|
      t.timestamps
    end
  end
end
