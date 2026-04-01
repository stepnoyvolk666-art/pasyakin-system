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

ActiveRecord::Schema[8.1].define(version: 2026_04_01_000006) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "certificates", force: :cascade do |t|
    t.string "certificate_number", null: false
    t.datetime "created_at", null: false
    t.date "issue_date", null: false
    t.bigint "master_id", null: false
    t.text "pdf_path"
    t.string "qr_code_data"
    t.text "qr_code_path"
    t.bigint "registry_object_id", null: false
    t.string "status", default: "APPROVED", null: false
    t.datetime "updated_at", null: false
    t.index ["certificate_number"], name: "index_certificates_on_certificate_number", unique: true
    t.index ["master_id"], name: "index_certificates_on_master_id"
    t.index ["registry_object_id"], name: "index_certificates_on_registry_object_id"
  end

  create_table "masters", force: :cascade do |t|
    t.boolean "active", default: true
    t.text "bio"
    t.boolean "certified", default: false
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.string "location"
    t.string "name", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.string "workshop_name"
    t.index ["email"], name: "index_masters_on_email", unique: true
    t.index ["reset_password_token"], name: "index_masters_on_reset_password_token", unique: true
  end

  create_table "object_photos", force: :cascade do |t|
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "file_name"
    t.string "file_path", null: false
    t.integer "file_size"
    t.boolean "is_primary", default: false
    t.string "minio_key"
    t.integer "position", default: 0
    t.bigint "registry_object_id", null: false
    t.datetime "updated_at", null: false
    t.index ["minio_key"], name: "index_object_photos_on_minio_key"
    t.index ["registry_object_id"], name: "index_object_photos_on_registry_object_id"
  end

  create_table "registry_objects", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "form"
    t.bigint "master_id", null: false
    t.string "material"
    t.string "name", null: false
    t.string "origin"
    t.boolean "published", default: false
    t.date "registry_date"
    t.string "registry_index", null: false
    t.string "series"
    t.string "system_tag", default: "VIA", null: false
    t.datetime "updated_at", null: false
    t.boolean "verified", default: true
    t.integer "year"
    t.index ["master_id"], name: "index_registry_objects_on_master_id"
    t.index ["name"], name: "index_registry_objects_on_name"
    t.index ["registry_index"], name: "index_registry_objects_on_registry_index", unique: true
    t.index ["system_tag"], name: "index_registry_objects_on_system_tag"
  end

  create_table "trace_logs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.string "registry_index", null: false
    t.string "result", null: false
    t.boolean "success", default: false
    t.datetime "updated_at", null: false
    t.text "user_agent"
    t.index ["created_at"], name: "index_trace_logs_on_created_at"
    t.index ["registry_index"], name: "index_trace_logs_on_registry_index"
  end

  add_foreign_key "certificates", "masters"
  add_foreign_key "certificates", "registry_objects", on_delete: :cascade
  add_foreign_key "object_photos", "registry_objects", on_delete: :cascade
  add_foreign_key "registry_objects", "masters"
end
