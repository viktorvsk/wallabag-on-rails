class UpdateEntryUniquenessIndexes < ActiveRecord::Migration[8.1]
  def up
    remove_index :entries, :url, if_exists: true
    remove_index :entries, :hashed_url, if_exists: true

    add_index :entries, [ :user_id, :url ], unique: true, name: "index_entries_on_user_id_and_url"
    add_index :entries, [ :user_id, :hashed_url ], unique: true, name: "index_entries_on_user_id_and_hashed_url", where: "hashed_url IS NOT NULL"
  end

  def down
    remove_index :entries, name: "index_entries_on_user_id_and_url", if_exists: true
    remove_index :entries, name: "index_entries_on_user_id_and_hashed_url", if_exists: true

    add_index :entries, :url, unique: true
    add_index :entries, :hashed_url, unique: true
  end
end
