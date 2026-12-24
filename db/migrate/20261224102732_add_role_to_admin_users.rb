class AddRoleToAdminUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :admin_users, :role, :string, default: "admin", null: false
    add_index :admin_users, :role
  end
end
