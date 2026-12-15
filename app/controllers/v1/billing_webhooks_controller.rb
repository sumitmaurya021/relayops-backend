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
        sub.update!(plan_tier: plan_tier, status: status, provider: payload.fetch("provider", "paddle"))
        workspace.update!(plan_tier: status == "canceled" ? "free" : plan_tier)
      end

      render json: { status: "ok" }, status: :ok
    rescue JSON::ParserError, KeyError => e
      render json: { error: "bad_request", message: e.message }, status: :bad_request
    end
  end
end
