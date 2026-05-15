ActiveRecord::Schema[8.1].define(version: 2026_05_13_092000) do
  create_table "orders", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "created_at_source", null: false
    t.string "discount_code"
    t.string "external_id", null: false
    t.json "items", default: [], null: false
    t.json "promotion_codes", default: [], null: false
    t.string "state", default: "OPEN", null: false
    t.datetime "updated_at", null: false
    t.index ["external_id"], name: "index_orders_on_external_id", unique: true
    t.index ["state"], name: "index_orders_on_state"
  end
end
