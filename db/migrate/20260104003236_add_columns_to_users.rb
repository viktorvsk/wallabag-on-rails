class AddColumnsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :username, :string, null: false
    add_column :users, :email, :string, null: false
    add_column :users, :name, :string
    add_column :users, :password_digest, :string

    add_index :users, :username, unique: true
    add_index :users, :email, unique: true
  end
end
