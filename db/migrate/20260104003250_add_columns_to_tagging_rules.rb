class AddColumnsToTaggingRules < ActiveRecord::Migration[8.2]
  def change
    add_reference :tagging_rules, :user, null: false, foreign_key: true
    add_column :tagging_rules, :rule, :text
  end
end
