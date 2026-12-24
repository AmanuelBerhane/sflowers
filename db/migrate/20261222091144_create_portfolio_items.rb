class CreatePortfolioItems < ActiveRecord::Migration[8.1]
  def change
    create_table :portfolio_items do |t|
      t.string :title, null: false
      t.string :category, null: false, default: "Bouquets"
      t.text :description
      t.decimal :price, precision: 10, scale: 2
      t.boolean :featured, null: false, default: false
      t.integer :position, null: false, default: 0

      t.timestamps
    end
  end
end
