class User < ApplicationRecord
  has_secure_password

  enum :role, { guest: 0, couple: 1, planner: 2, admin: 3 }, validate: true
  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 12 }, if: -> { password.present? }

  def can_manage_wedding?
    couple? || planner? || admin?
  end
end
