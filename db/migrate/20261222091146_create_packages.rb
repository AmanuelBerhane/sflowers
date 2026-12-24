class CreatePackages < ActiveRecord::Migration[8.1]
  def change
    create_table :packages do |t|
      t.string :name, null: false
      t.text :description
      t.decimal :price, precision: 10, scale: 2, null: false
      t.text :items_included
      t.boolean :active, null: false, default: true
      t.boolean :featured, null: false, default: false

      t.timestamps
    end
  end
end
