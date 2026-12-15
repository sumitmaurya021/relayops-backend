# frozen_string_literal: true

class Endpoint < ApplicationRecord
  SOURCE_TYPES = %w[custom stripe github shopify twilio].freeze

  belongs_to :workspace
  has_many :webhook_events, dependent: :destroy

  validates :name, presence: true, length: { maximum: 100 }
  validates :ingest_token, presence: true, uniqueness: true
  validates :signing_secret, presence: true
  validates :source_type, inclusion: { in: SOURCE_TYPES }
  validates :max_retries, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 10 }
  validate :target_url_must_be_valid_http_url
  validate :workspace_cannot_change_with_events, on: :update

  before_validation :generate_tokens, on: :create

  scope :active, -> { where(is_active: true) }

  private

  def generate_tokens
    self.ingest_token ||= "ep_#{SecureRandom.hex(16)}"
    self.signing_secret ||= "whsec_#{SecureRandom.hex(24)}"
  end

  def target_url_must_be_valid_http_url
    return if target_url.blank?

    uri = URI.parse(target_url)
    unless uri.is_a?(URI::HTTP) && uri.host.present?
      errors.add(:target_url, "must be a valid HTTP or HTTPS URL")
      return
    end

    if Rails.env.production? && %w[localhost 127.0.0.1 0.0.0.0 169.254.169.254].include?(uri.host.downcase)
      errors.add(:target_url, "cannot point to internal or metadata hosts")
    end
  rescue URI::InvalidURIError
    errors.add(:target_url, "is not a valid URL")
  end

  def workspace_cannot_change_with_events
    return unless will_save_change_to_workspace_id? && webhook_events.exists?

    errors.add(:workspace_id, "cannot be changed when webhook events exist")
  end
end
