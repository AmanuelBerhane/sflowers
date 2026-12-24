class AdminUser < ApplicationRecord
  has_secure_password

  ROLES = %w[admin clerk].freeze
  MIN_PASSWORD_LENGTH = 8

  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :username, presence: true,
                       uniqueness: { case_sensitive: false },
                       length: { in: 3..30 },
                       format: { with: /\A[a-zA-Z0-9_.-]+\z/, message: "only allows letters, numbers, dots, underscores, and hyphens" }
  validates :name, presence: true
  validates :role, inclusion: { in: ROLES }
  validates :password_confirmation, presence: true, if: -> { new_record? || password.present? }
  validate :password_complexity, if: -> { new_record? || password.present? }

  before_validation :normalize_identifiers

  def admin?
    role == "admin"
  end

  def clerk?
    role == "clerk"
  end

  def self.find_by_login(login)
    normalized = login.to_s.downcase.strip
    return nil if normalized.blank?

    where("LOWER(email) = :login OR LOWER(username) = :login", login: normalized).first
  end

  private

  def normalize_identifiers
    self.email = email.to_s.downcase.strip if email.present?
    self.username = username.to_s.downcase.strip if username.present?
  end

  def password_complexity
    return if password.blank?

    if password.length < MIN_PASSWORD_LENGTH
      errors.add(:password, "must be at least #{MIN_PASSWORD_LENGTH} characters long")
    end
    unless password.match?(/[A-Z]/) && password.match?(/[a-z]/) && password.match?(/\d/) && password.match?(/[^A-Za-z0-9]/)
      errors.add(:password, "must include uppercase, lowercase, a number, and a special character")
    end
  end
end
