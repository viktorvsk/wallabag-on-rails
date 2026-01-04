# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.2].define(version: 2026_01_04_010726) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "annotations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "quote"
    t.text "ranges"
    t.text "text"
    t.datetime "updated_at", null: false
  end

  create_table "entries", force: :cascade do |t|
    t.boolean "archived", default: false, null: false
    t.text "authors"
    t.text "content"
    t.datetime "created_at", null: false
    t.string "hashed_url"
    t.string "language"
    t.string "origin_url"
    t.string "preview_picture"
    t.boolean "public", default: false, null: false
    t.string "public_uid"
    t.datetime "published_at"
    t.boolean "starred", default: false, null: false
    t.text "title"
    t.datetime "updated_at", null: false
    t.string "url", null: false
    t.bigint "user_id", null: false
    t.index ["archived"], name: "index_entries_on_archived"
    t.index ["created_at"], name: "index_entries_on_created_at"
    t.index ["hashed_url"], name: "index_entries_on_hashed_url", unique: true
    t.index ["public"], name: "index_entries_on_public"
    t.index ["public_uid"], name: "index_entries_on_public_uid", unique: true
    t.index ["starred"], name: "index_entries_on_starred"
    t.index ["updated_at"], name: "index_entries_on_updated_at"
    t.index ["url"], name: "index_entries_on_url", unique: true
    t.index ["user_id"], name: "index_entries_on_user_id"
  end

  create_table "entry_annotations", force: :cascade do |t|
    t.bigint "annotation_id", null: false
    t.datetime "created_at", null: false
    t.bigint "entry_id", null: false
    t.datetime "updated_at", null: false
    t.index ["annotation_id"], name: "index_entry_annotations_on_annotation_id"
    t.index ["entry_id", "annotation_id"], name: "index_entry_annotations_on_entry_id_and_annotation_id", unique: true
    t.index ["entry_id"], name: "index_entry_annotations_on_entry_id"
  end

  create_table "entry_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "entry_id", null: false
    t.bigint "tag_id", null: false
    t.datetime "updated_at", null: false
    t.index ["entry_id", "tag_id"], name: "index_entry_tags_on_entry_id_and_tag_id", unique: true
    t.index ["entry_id"], name: "index_entry_tags_on_entry_id"
    t.index ["tag_id"], name: "index_entry_tags_on_tag_id"
  end

  create_table "oauth_clients", force: :cascade do |t|
    t.string "client_id"
    t.string "client_secret"
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["client_id"], name: "index_oauth_clients_on_client_id", unique: true
    t.index ["user_id"], name: "index_oauth_clients_on_user_id"
  end

  create_table "tagging_rules", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "rule"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_tagging_rules_on_user_id"
  end

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "label", null: false
    t.datetime "updated_at", null: false
    t.index ["label"], name: "index_tags_on_label", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name"
    t.string "password_digest"
    t.datetime "updated_at", null: false
    t.string "username", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  add_foreign_key "entries", "users"
  add_foreign_key "entry_annotations", "annotations"
  add_foreign_key "entry_annotations", "entries"
  add_foreign_key "entry_tags", "entries"
  add_foreign_key "entry_tags", "tags"
  add_foreign_key "oauth_clients", "users"
  add_foreign_key "tagging_rules", "users"
end
