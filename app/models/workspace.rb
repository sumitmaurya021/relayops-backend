# frozen_string_literal: true

class Workspace < ApplicationRecord
  PLAN_TIERS = %w[free pro business enterprise].freeze

  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :endpoints, dependent: :destroy
  has_many :webhook_events, dependent: :destroy
  has_many :api_keys, dependent: :destroy
  has_many :alert_channels, dependent: :destroy
  has_many :subscriptions, dependent: :destroy

  validates :name, presence: true, length: { maximum: 100 }
  validates :slug, presence: true, uniqueness: { case_sensitive: false },
                   format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/, message: "must be lowercase alphanumeric with hyphens" }
  validates :plan_tier, inclusion: { in: PLAN_TIERS }

  before_validation :normalize_slug

  private

  def normalize_slug
    self.slug = slug.to_s.strip.downcase if slug.present?
  end
end
