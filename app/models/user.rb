class User < ApplicationRecord
  has_many :scraping_tasks, dependent: :destroy

  VALID_EMAIL_REGEX = /\A[^\s@]+@[^\s@]+\.[^\s@]+\z/

  validates :email, presence: true, uniqueness: true, format: { with: VALID_EMAIL_REGEX }
end
