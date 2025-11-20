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

ActiveRecord::Schema[8.1].define(version: 2025_11_20_023806) do
  create_table "alerts", force: :cascade do |t|
    t.string "category"
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "last_indexed_date"
    t.string "nps_id"
    t.string "park_code"
    t.integer "park_id", null: false
    t.json "properties"
    t.string "title"
    t.datetime "updated_at", null: false
    t.string "url"
    t.index ["category"], name: "index_alerts_on_category"
    t.index ["last_indexed_date"], name: "index_alerts_on_last_indexed_date"
    t.index ["nps_id"], name: "index_alerts_on_nps_id", unique: true
    t.index ["park_code"], name: "index_alerts_on_park_code"
    t.index ["park_id"], name: "index_alerts_on_park_id"
  end

  create_table "parks", force: :cascade do |t|
    t.string "code"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "designation"
    t.date "established_date"
    t.string "full_name"
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.string "name"
    t.json "properties"
    t.string "states"
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_parks_on_code", unique: true
    t.index ["designation"], name: "index_parks_on_designation"
    t.index ["states"], name: "index_parks_on_states"
  end

  add_foreign_key "alerts", "parks"
end
