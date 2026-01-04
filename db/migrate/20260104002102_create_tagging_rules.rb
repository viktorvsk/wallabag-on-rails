class CreateTaggingRules < ActiveRecord::Migration[8.2]
  def change
    create_table :tagging_rules do |t|
      t.timestamps
    end
  end
end
