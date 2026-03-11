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

ActiveRecord::Schema[8.1].define(version: 2026_03_11_123251) do
  create_table "activities", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "ended_at", null: false
    t.integer "extension_id", null: false
    t.text "notes"
    t.integer "sense_id", null: false
    t.datetime "started_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["extension_id"], name: "index_activities_on_extension_id"
    t.index ["sense_id"], name: "index_activities_on_sense_id"
    t.index ["user_id", "started_at", "ended_at"], name: "index_activities_on_user_id_and_started_at_and_ended_at"
    t.index ["user_id"], name: "index_activities_on_user_id"
  end

  create_table "extensions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.text "enhances"
    t.string "name", null: false
    t.text "obsolesces"
    t.text "retrieves"
    t.text "reverses"
    t.string "temperature"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_extensions_on_user_id"
  end

  create_table "impacts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "extension_id", null: false
    t.boolean "primary", default: false, null: false
    t.integer "sense_id", null: false
    t.datetime "updated_at", null: false
    t.index ["extension_id", "sense_id"], name: "index_impacts_on_extension_id_and_sense_id", unique: true
    t.index ["extension_id"], name: "index_impacts_on_extension_id"
    t.index ["sense_id"], name: "index_impacts_on_sense_id"
  end

  create_table "senses", force: :cascade do |t|
    t.string "color"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id", "name"], name: "index_senses_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_senses_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "confirmation_sent_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.integer "failed_attempts", default: 0, null: false
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.datetime "locked_at"
    t.string "name", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "sign_in_count", default: 0, null: false
    t.string "unconfirmed_email"
    t.string "unlock_token"
    t.datetime "updated_at", null: false
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["unlock_token"], name: "index_users_on_unlock_token", unique: true
  end

  add_foreign_key "activities", "extensions"
  add_foreign_key "activities", "senses"
  add_foreign_key "activities", "users"
  add_foreign_key "extensions", "users"
  add_foreign_key "impacts", "extensions"
  add_foreign_key "impacts", "senses"
  add_foreign_key "senses", "users"
end
