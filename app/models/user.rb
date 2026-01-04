class User < ApplicationRecord
  has_secure_password

  has_many :entries, dependent: :destroy
  has_many :tagging_rules, dependent: :destroy
  has_many :oauth_clients, dependent: :destroy

  validates :username, presence: true, uniqueness: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
end
