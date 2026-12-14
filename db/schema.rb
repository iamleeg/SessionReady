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

ActiveRecord::Schema[8.1].define(version: 2026_12_14_180000) do
  create_table "cache_lookup_tallies", force: :cascade do |t|
    t.datetime "week_start", null: false
    t.integer "hits", default: 0, null: false
    t.integer "misses", default: 0, null: false
    t.index ["week_start"], name: "index_cache_lookup_tallies_on_week_start", unique: true
  end

  create_table "error_reports", force: :cascade do |t|
    t.string "origin", null: false
    t.string "step_use_case"
    t.integer "step_number"
    t.datetime "occurred_at", null: false
    t.string "summary", null: false
    t.text "description", default: "", null: false
    t.text "technical_detail", default: "", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["occurred_at"], name: "index_error_reports_on_occurred_at"
    t.index ["origin", "occurred_at"], name: "index_error_reports_on_origin_and_occurred_at"
  end

  create_table "error_tallies", force: :cascade do |t|
    t.string "origin", null: false
    t.datetime "week_start", null: false
    t.integer "count", default: 0, null: false
    t.datetime "last_occurred_at", null: false
    t.index ["origin", "week_start"], name: "index_error_tallies_on_origin_and_week_start", unique: true
  end

  create_table "musicians", force: :cascade do |t|
    t.string "username", null: false
    t.string "credential_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "dots_display_mode", default: "sheet_music", null: false
    t.boolean "shortcuts_enabled", default: true, null: false
    t.boolean "administrator", default: false, null: false
    t.index ["username"], name: "index_musicians_on_username", unique: true
  end

  create_table "sign_ins", force: :cascade do |t|
    t.integer "musician_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["musician_id"], name: "index_sign_ins_on_musician_id"
  end

  create_table "the_session_settings", force: :cascade do |t|
    t.integer "setting_id", null: false
    t.integer "tune_id", null: false
    t.string "key"
    t.string "meter"
    t.text "abc", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["setting_id"], name: "index_the_session_settings_on_setting_id", unique: true
    t.index ["tune_id"], name: "index_the_session_settings_on_tune_id"
  end

  create_table "the_session_tunes", force: :cascade do |t|
    t.integer "tune_id", null: false
    t.string "name", null: false
    t.string "tune_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tune_id"], name: "index_the_session_tunes_on_tune_id", unique: true
  end

  create_table "tunebooks", force: :cascade do |t|
    t.integer "musician_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["musician_id"], name: "index_tunebooks_on_musician_id", unique: true
  end

  create_table "tunes", force: :cascade do |t|
    t.integer "tunebook_id", null: false
    t.string "title", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "length"
    t.text "dots"
    t.string "last_practised"
    t.integer "confidence"
    t.integer "key_tonic"
    t.integer "key_mode"
    t.integer "tune_type"
    t.integer "beats_per_bar"
    t.integer "beat_unit"
    t.index ["tunebook_id", "title"], name: "index_tunes_on_tunebook_id_and_title", unique: true
    t.index ["tunebook_id"], name: "index_tunes_on_tunebook_id"
  end

  add_foreign_key "sign_ins", "musicians"
  add_foreign_key "tunebooks", "musicians"
  add_foreign_key "tunes", "tunebooks"
end
