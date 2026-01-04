require "securerandom"

class OauthClient < ApplicationRecord
  belongs_to :user, optional: true

  validates :client_id, presence: true, uniqueness: true
  validates :client_secret, presence: true

  before_validation :generate_credentials, on: :create, if: -> { client_id.blank? || client_secret.blank? }

  def self.find_by_credentials(client_id, client_secret)
    find_by(client_id: client_id, client_secret: client_secret)
  end

  private

  def generate_credentials
    self.client_id ||= SecureRandom.hex(16)
    self.client_secret ||= SecureRandom.hex(32)
  end
end
