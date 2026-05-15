class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.string :external_id, null: false
      t.string :state, null: false, default: "OPEN"
      t.datetime :created_at_source, null: false
      t.json :items, null: false, default: []
      t.json :promotion_codes, null: false, default: []
      t.string :discount_code

      t.timestamps
    end
    add_index :orders, :external_id, unique: true
    add_index :orders, :state
  end
end
