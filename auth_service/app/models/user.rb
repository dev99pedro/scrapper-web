class User < ApplicationRecord
  has_secure_password

  VALID_EMAIL_REGEX = /\A[^\s@]+@[^\s@]+\.[^\s@]+\z/

  validates :email, presence: true, uniqueness: true, format: { with: VALID_EMAIL_REGEX }
  validates :password, length: { minimum: 8 }, if: -> { password.present? }
end
