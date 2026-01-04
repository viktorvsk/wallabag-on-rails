class AddColumnsToEntries < ActiveRecord::Migration[8.2]
  def change
    add_reference :entries, :user, null: false, foreign_key: true
    add_column :entries, :url, :string, null: false
    add_column :entries, :hashed_url, :string
    add_column :entries, :title, :text
    add_column :entries, :content, :text
    add_column :entries, :language, :string
    add_column :entries, :preview_picture, :string
    add_column :entries, :published_at, :datetime
    add_column :entries, :authors, :text
    add_column :entries, :archived, :boolean, default: false, null: false
    add_column :entries, :starred, :boolean, default: false, null: false
    add_column :entries, :public, :boolean, default: false, null: false
    add_column :entries, :public_uid, :string
    add_column :entries, :origin_url, :string

    add_index :entries, :url, unique: true
    add_index :entries, :hashed_url, unique: true
    add_index :entries, :public_uid, unique: true
    add_index :entries, :archived
    add_index :entries, :starred
    add_index :entries, :public
    add_index :entries, :created_at
    add_index :entries, :updated_at
  end
end
