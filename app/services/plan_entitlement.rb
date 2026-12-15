# frozen_string_literal: true

class PlanEntitlement
  LIMITS = {
    "free" => { monthly_events: 10_000, max_endpoints: 2, retention_days: 3 },
    "pro" => { monthly_events: 250_000, max_endpoints: 15, retention_days: 14 },
    "business" => { monthly_events: 2_000_000, max_endpoints: Float::INFINITY, retention_days: 30 },
    "enterprise" => { monthly_events: 10_000_000, max_endpoints: Float::INFINITY, retention_days: 90 }
  }.freeze

  def self.limits_for(plan_tier)
    LIMITS.fetch(plan_tier.to_s, LIMITS["free"])
  end

  def self.monthly_events_used(workspace)
    workspace.webhook_events.where("received_at >= ?", Time.current.beginning_of_month).count
  end

  def self.within_event_quota?(workspace)
    limits = limits_for(workspace.plan_tier)
    monthly_events_used(workspace) < limits[:monthly_events]
  end

  def self.can_create_endpoint?(workspace)
    limits = limits_for(workspace.plan_tier)
    workspace.endpoints.count < limits[:max_endpoints]
  end
end
