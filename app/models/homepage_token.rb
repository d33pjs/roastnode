require "digest"
require "securerandom"

class HomepageToken < ApplicationRecord
  belongs_to :workspace

  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true, uniqueness: { scope: :workspace_id }
  validates :token_digest, presence: true
  validate :household_workspace
  validate :valid_time_zone

  def self.issue!(workspace:, name:, time_zone:)
    token = SecureRandom.hex(32)
    create!(workspace:, name:, time_zone:, token_digest: Digest::SHA256.hexdigest(token))
    token
  end

  def self.authenticate(token)
    find_by(token_digest: Digest::SHA256.hexdigest(token))
  end

  private
    def household_workspace
      errors.add(:workspace, "must be a household") unless workspace&.household?
    end

    def valid_time_zone
      errors.add(:time_zone, :invalid) unless Time.find_zone(time_zone)
    end
end
