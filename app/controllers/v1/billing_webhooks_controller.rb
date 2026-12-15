# frozen_string_literal: true

module V1
  class BillingWebhooksController < ApplicationController
    def create
      secret = ENV.fetch("BILLING_WEBHOOK_SECRET", Rails.application.secret_key_base)
      raw_body = request.raw_post.to_s
      signature = request.headers["X-Billing-Signature"]

      unless WebhookSignatureVerifier.valid?(secret: secret, raw_body: raw_body, signature_header: signature)
        return render json: { error: "unauthorized", message: "Invalid billing signature" }, status: :unauthorized
      end

      payload = JSON.parse(raw_body)
      workspace = Workspace.find(payload.fetch("workspace_id"))
      plan_tier = payload.fetch("plan_tier")
      status = payload.fetch("status", "active")
      ext_id = payload.fetch("external_subscription_id")

      ActiveRecord::Base.transaction do
        sub = workspace.subscriptions.find_or_initialize_by(external_subscription_id: ext_id)
        event_ts = payload["event_timestamp"].present? ? Time.zone.parse(payload["event_timestamp"].to_s) : Time.current

        if sub.persisted? && event_ts < sub.updated_at
          return render json: { status: "ignored", reason: "stale_event" }, status: :ok
        end

        sub.update!(plan_tier: plan_tier, status: status, provider: payload.fetch("provider", "paddle"))
        active_sub = workspace.subscriptions.where(status: %w[trialing active]).order(updated_at: :desc).first
        workspace.update!(plan_tier: active_sub&.plan_tier || "free")
      end

      render json: { status: "ok" }, status: :ok
    rescue JSON::ParserError, KeyError => e
      render json: { error: "bad_request", message: e.message }, status: :bad_request
    end
  end
end
