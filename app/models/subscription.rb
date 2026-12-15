# frozen_string_literal: true

class Subscription < ApplicationRecord
  PROVIDERS = %w[paddle stripe].freeze
  STATUSES = %w[trialing active past_due canceled].freeze

  belongs_to :workspace

  validates :provider, presence: true, inclusion: { in: PROVIDERS }
  validates :external_subscription_id, presence: true, uniqueness: true
  validates :plan_tier, presence: true, inclusion: { in: Workspace::PLAN_TIERS }
  validates :status, presence: true, inclusion: { in: STATUSES }
end
