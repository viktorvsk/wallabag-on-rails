class CreateTags < ActiveRecord::Migration[8.2]
  def change
    create_table :tags do |t|
      t.timestamps
    end
  end
end
