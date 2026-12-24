class CreateStoreSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :store_settings do |t|
      t.string :store_name, null: false, default: "Bloom & Stem"
      t.string :tagline
      t.text :phone_numbers
      t.text :address
      t.string :opening_hours
      t.decimal :latitude, precision: 10, scale: 7
      t.decimal :longitude, precision: 10, scale: 7
      t.text :payment_instructions

      t.timestamps
    end
  end
end
