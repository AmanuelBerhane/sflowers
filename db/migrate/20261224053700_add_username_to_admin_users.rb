class AddUsernameToAdminUsers < ActiveRecord::Migration[8.1]
  def up
    add_column :admin_users, :username, :string

    AdminUser.reset_column_information
    AdminUser.find_each do |admin|
      base = admin.email.to_s.split("@").first.gsub(/[^a-zA-Z0-9_.-]/, "").presence || "admin"
      candidate = base.downcase
      suffix = 1
      while AdminUser.where(username: candidate).where.not(id: admin.id).exists?
        candidate = "#{base.downcase}#{suffix}"
        suffix += 1
      end
      admin.update_columns(username: candidate)
    end

    change_column_null :admin_users, :username, false
    add_index :admin_users, :username, unique: true
  end

  def down
    remove_index :admin_users, :username
    remove_column :admin_users, :username
  end
end
