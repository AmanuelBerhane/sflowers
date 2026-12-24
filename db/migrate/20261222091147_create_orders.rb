class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.string :order_number, null: false
      t.string :customer_name, null: false
      t.string :customer_phone, null: false
      t.string :fulfillment_type, null: false
      t.text :delivery_address
      t.references :orderable, polymorphic: true, null: false
      t.integer :quantity, null: false, default: 1
      t.text :notes
      t.date :preferred_date
      t.string :payment_method, null: false
      t.string :payment_status, null: false, default: "unpaid"
      t.string :order_status, null: false, default: "pending"
      t.decimal :total_price, precision: 10, scale: 2
      t.datetime :verified_at

      t.timestamps
    end

    add_index :orders, :order_number, unique: true
    add_index :orders, :payment_status
    add_index :orders, :order_status
  end
end
