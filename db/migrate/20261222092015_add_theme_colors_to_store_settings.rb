class AddThemeColorsToStoreSettings < ActiveRecord::Migration[8.1]
  def change
    add_column :store_settings, :bg_color, :string, default: "#FAF7F2", null: false
    add_column :store_settings, :surface_color, :string, default: "#FFFFFF", null: false
    add_column :store_settings, :primary_color, :string, default: "#1F3A2E", null: false
    add_column :store_settings, :accent_color, :string, default: "#C87D6B", null: false
    add_column :store_settings, :ink_color, :string, default: "#1C2B23", null: false
  end
end
