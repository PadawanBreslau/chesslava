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

ActiveRecord::Schema[8.1].define(version: 2026_12_25_130000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accounts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "email", null: false
    t.string "encrypted_password", null: false
    t.integer "failed_attempts", default: 0, null: false
    t.datetime "locked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "creator_name"
    t.string "creator_club"
    t.string "creator_role"
    t.string "creator_contact"
    t.text "printable_footer_note"
    t.string "preferred_language", default: "en", null: false
    t.string "notation", default: "letters", null: false
    t.string "board_theme", default: "terracotta", null: false
    t.boolean "no_confirmation_needed", default: false, null: false
    t.index ["email"], name: "index_accounts_on_email", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.uuid "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "administrators", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "email", null: false
    t.string "encrypted_password", null: false
    t.integer "failed_attempts", default: 0, null: false
    t.datetime "locked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_administrators_on_email", unique: true
  end

  create_table "categories", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "description_en"
    t.integer "ordinal_number", null: false
    t.index ["slug"], name: "index_categories_on_slug", unique: true
  end

  create_table "categories_positions", id: false, force: :cascade do |t|
    t.uuid "position_id", null: false
    t.uuid "category_id", null: false
    t.index ["category_id"], name: "index_categories_positions_on_category_id"
    t.index ["position_id", "category_id"], name: "index_categories_positions_on_position_id_and_category_id", unique: true
  end

  create_table "levels", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "ordinal_value", null: false
    t.integer "min_rating"
    t.integer "max_rating"
    t.index ["slug"], name: "index_levels_on_slug", unique: true
  end

  create_table "levels_positions", id: false, force: :cascade do |t|
    t.uuid "position_id", null: false
    t.uuid "level_id", null: false
    t.index ["level_id"], name: "index_levels_positions_on_level_id"
    t.index ["position_id", "level_id"], name: "index_levels_positions_on_position_id_and_level_id", unique: true
  end

  create_table "position_lists", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.string "description"
    t.boolean "visible", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "slug"], name: "index_position_lists_on_account_id_and_slug", unique: true
    t.index ["account_id"], name: "index_position_lists_on_account_id"
  end

  create_table "position_lists_positions", id: false, force: :cascade do |t|
    t.uuid "position_list_id", null: false
    t.uuid "position_id", null: false
    t.index ["position_id"], name: "index_position_lists_positions_on_position_id"
    t.index ["position_list_id", "position_id"], name: "index_position_lists_positions_uniqueness", unique: true
  end

  create_table "position_votes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "position_id", null: false
    t.uuid "account_id", null: false
    t.integer "stars", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_position_votes_on_account_id"
    t.index ["position_id", "account_id"], name: "index_position_votes_on_position_id_and_account_id", unique: true
    t.index ["position_id"], name: "index_position_votes_on_position_id"
    t.check_constraint "stars >= 1 AND stars <= 5", name: "position_votes_stars_range"
  end

  create_table "positions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "ordinal_number", null: false
    t.jsonb "metadata", default: {}
    t.string "fen", null: false
    t.string "solution"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "external_id"
    t.decimal "average_vote", precision: 4, scale: 2
    t.index ["external_id"], name: "index_positions_on_external_id", unique: true
    t.index ["fen"], name: "index_positions_on_fen", unique: true
    t.index ["ordinal_number"], name: "index_positions_on_ordinal_number", unique: true
  end

  create_table "positions_subcategories", id: false, force: :cascade do |t|
    t.uuid "position_id", null: false
    t.uuid "subcategory_id", null: false
    t.index ["position_id", "subcategory_id"], name: "idx_on_position_id_subcategory_id_dd98217a94", unique: true
    t.index ["subcategory_id"], name: "index_positions_subcategories_on_subcategory_id"
  end

  create_table "subcategories", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "description_en"
    t.uuid "category_id", null: false
    t.integer "ordinal_number", null: false
    t.index ["category_id", "slug"], name: "index_subcategories_on_category_id_and_slug", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "categories_positions", "categories", on_delete: :cascade
  add_foreign_key "categories_positions", "positions", on_delete: :cascade
  add_foreign_key "levels_positions", "levels", on_delete: :cascade
  add_foreign_key "levels_positions", "positions", on_delete: :cascade
  add_foreign_key "position_lists", "accounts"
  add_foreign_key "position_lists_positions", "position_lists", on_delete: :cascade
  add_foreign_key "position_lists_positions", "positions", on_delete: :cascade
  add_foreign_key "position_votes", "accounts", on_delete: :cascade
  add_foreign_key "position_votes", "positions", on_delete: :cascade
  add_foreign_key "positions_subcategories", "positions", on_delete: :cascade
  add_foreign_key "positions_subcategories", "subcategories", on_delete: :cascade
  add_foreign_key "subcategories", "categories"
end
