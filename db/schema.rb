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

ActiveRecord::Schema[8.1].define(version: 2026_04_01_152041) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_admin_comments", force: :cascade do |t|
    t.bigint "author_id"
    t.string "author_type"
    t.text "body"
    t.datetime "created_at", null: false
    t.string "namespace"
    t.bigint "resource_id"
    t.string "resource_type"
    t.datetime "updated_at", null: false
    t.index ["author_type", "author_id"], name: "index_active_admin_comments_on_author"
    t.index ["namespace"], name: "index_active_admin_comments_on_namespace"
    t.index ["resource_type", "resource_id"], name: "index_active_admin_comments_on_resource"
  end

  create_table "admin_users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admin_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_admin_users_on_reset_password_token", unique: true
  end

  create_table "masters", force: :cascade do |t|
    t.string "company"
    t.datetime "created_at", null: false
    t.string "email"
    t.string "encrypted_password", default: "", null: false
    t.string "name"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.index ["company"], name: "index_masters_on_company"
    t.index ["email"], name: "index_masters_on_email"
    t.index ["reset_password_token"], name: "index_masters_on_reset_password_token", unique: true
  end

  create_table "registry_objects", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "master_id", null: false
    t.string "material"
    t.string "name"
    t.string "origin"
    t.text "photo"
    t.string "registry_index"
    t.string "series"
    t.string "unique_code"
    t.datetime "updated_at", null: false
    t.integer "year"
    t.index ["created_at"], name: "index_registry_objects_on_created_at"
    t.index ["master_id"], name: "index_registry_objects_on_master_id"
    t.index ["registry_index"], name: "index_registry_objects_on_registry_index", unique: true
    t.index ["series"], name: "index_registry_objects_on_series"
    t.index ["unique_code"], name: "index_registry_objects_on_unique_code", unique: true
    t.index ["year"], name: "index_registry_objects_on_year"
  end

  create_table "traces", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "registry_index"
    t.bigint "registry_object_id", null: false
    t.string "status"
    t.datetime "updated_at", null: false
    t.datetime "verified_at"
    t.index ["registry_object_id"], name: "index_traces_on_registry_object_id"
    t.index ["status"], name: "index_traces_on_status"
    t.index ["verified_at"], name: "index_traces_on_verified_at"
  end

  add_foreign_key "registry_objects", "masters"
  add_foreign_key "traces", "registry_objects"
end
