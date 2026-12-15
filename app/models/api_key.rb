# frozen_string_literal: true

require "digest"

class ApiKey < ApplicationRecord
  belongs_to :workspace

  attr_reader :raw_key

  validates :name, presence: true, length: { maximum: 100 }
  validates :key_prefix, presence: true
  validates :key_digest, presence: true, uniqueness: true

  before_validation :generate_key_pair, on: :create

  scope :active, -> { where(revoked_at: nil) }

  def self.digest(raw_key)
    Digest::SHA256.hexdigest(raw_key.to_s)
  end

  def self.authenticate(raw_key)
    return nil if raw_key.blank?

    active.find_by(key_digest: digest(raw_key))
  end

  def revoke!
    update!(revoked_at: Time.current)
  end

  def revoked?
    revoked_at.present?
  end

  private

  def generate_key_pair
    return if key_digest.present?

    @raw_key = "rk_live_#{SecureRandom.hex(24)}"
    self.key_prefix = @raw_key[0, 12]
    self.key_digest = self.class.digest(@raw_key)
  end
end
