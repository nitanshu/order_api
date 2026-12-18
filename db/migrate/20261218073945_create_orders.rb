class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :customer, null: false, foreign_key: true
      t.string :order_number
      t.string :status, null: false, default: "pending_inventory"
      t.decimal :total_amount, precision: 10, scale: 2, null: false

      t.timestamps
    end
    add_index :orders, :order_number, unique: true
  end
end
