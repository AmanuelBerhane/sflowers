require "rails_helper"

RSpec.describe AdminUser, type: :model do
  let(:strong_password) { "Fl0w3r!#{Faker::Alphanumeric.alpha(number: 6).capitalize}" }

  def build_admin(overrides = {})
    AdminUser.new({
      name: Faker::Name.name,
      username: Faker::Internet.unique.username(specifier: 6..14, separators: %w[_ -]),
      email: Faker::Internet.unique.email,
      role: "admin",
      password: strong_password,
      password_confirmation: strong_password
    }.merge(overrides))
  end

  describe "validations" do
    it "is valid with Faker-generated attributes and a strong password" do
      expect(build_admin).to be_valid
    end

    it "requires name, email, and username" do
      expect(build_admin(name: nil)).not_to be_valid
      expect(build_admin(email: nil)).not_to be_valid
      expect(build_admin(username: nil)).not_to be_valid
    end

    it "validates email format and uniqueness case-insensitively" do
      existing = build_admin
      existing.save!

      duplicate = build_admin(email: existing.email.upcase)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:email]).to be_present

      bad_email = build_admin(email: "not-an-email")
      expect(bad_email).not_to be_valid
    end

    it "validates username format, length, and uniqueness case-insensitively" do
      existing = build_admin
      existing.save!

      expect(build_admin(username: existing.username.upcase)).not_to be_valid
      expect(build_admin(username: "ab")).not_to be_valid
      expect(build_admin(username: "bad user!")).not_to be_valid
    end

    it "validates role inclusion (admin or clerk)" do
      expect(build_admin(role: "admin")).to be_valid
      expect(build_admin(role: "clerk")).to be_valid
      expect(build_admin(role: "superadmin")).not_to be_valid
    end

    it "enforces minimum 8-character complex password and confirmation match" do
      expect(build_admin(password: "Ab1!xyz", password_confirmation: "Ab1!xyz")).not_to be_valid
      expect(build_admin(password: "lowercase1!", password_confirmation: "lowercase1!")).not_to be_valid
      expect(build_admin(password: "UPPERCASE1!", password_confirmation: "UPPERCASE1!")).not_to be_valid
      expect(build_admin(password: "NoDigitsHere!", password_confirmation: "NoDigitsHere!")).not_to be_valid
      expect(build_admin(password: "NoSpecial123", password_confirmation: "NoSpecial123")).not_to be_valid
      expect(build_admin(password: strong_password, password_confirmation: "Different!99")).not_to be_valid
    end
  end

  describe "normalization and lookup" do
    it "normalizes email and username to lowercase stripped strings" do
      admin = build_admin(email: "  #{Faker::Internet.email.upcase}  ", username: "  Flower_Admin  ")
      admin.save!
      expect(admin.email).to eq(admin.email.downcase.strip)
      expect(admin.username).to eq("flower_admin")
    end

    it "finds by either email or username via .find_by_login" do
      admin = build_admin
      admin.save!

      expect(AdminUser.find_by_login(admin.email.upcase)).to eq(admin)
      expect(AdminUser.find_by_login(admin.username.upcase)).to eq(admin)
      expect(AdminUser.find_by_login("   ")).to be_nil
      expect(AdminUser.find_by_login("unknown_user")).to be_nil
    end
  end

  describe "role helpers" do
    it "reports #admin? and #clerk? accurately" do
      admin = build_admin(role: "admin")
      clerk = build_admin(role: "clerk")

      expect(admin.admin?).to be true
      expect(admin.clerk?).to be false
      expect(clerk.clerk?).to be true
      expect(clerk.admin?).to be false
    end
  end
end
