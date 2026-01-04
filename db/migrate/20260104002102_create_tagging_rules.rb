class CreateTaggingRules < ActiveRecord::Migration[8.1]
  def change
    create_table :tagging_rules do |t|
      t.timestamps
    end
  end
end
