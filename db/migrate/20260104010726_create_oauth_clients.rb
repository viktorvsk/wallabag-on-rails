class CreateOauthClients < ActiveRecord::Migration[8.2]
  def change
    create_table :oauth_clients do |t|
      t.string :client_id
      t.string :client_secret
      t.string :name
      t.references :user, null: true, foreign_key: true

      t.timestamps
    end
    add_index :oauth_clients, :client_id, unique: true
  end
end
