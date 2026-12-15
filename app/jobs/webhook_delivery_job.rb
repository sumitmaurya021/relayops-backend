# frozen_string_literal: true

class WebhookDeliveryJob < ApplicationJob
  queue_as :default

  def perform(webhook_event_id)
    event = WebhookEvent.includes(:endpoint).find_by(id: webhook_event_id)
    return if event.nil? || event.status == "delivered"

    attempt_number = event.attempts_count + 1
    result = WebhookDispatcher.call(event)

    ActiveRecord::Base.transaction do
      event.delivery_attempts.create!(
        attempt_number: attempt_number,
        response_status: result.status_code,
        response_body: result.body,
        latency_ms: result.latency_ms,
        error_message: result.error_message,
        attempted_at: Time.current
      )

      if result.success?
        event.update!(status: "delivered", attempts_count: attempt_number, delivered_at: Time.current)
      elsif attempt_number >= event.endpoint.max_retries
        event.update!(status: "dlq", attempts_count: attempt_number)
      else
        event.update!(status: "failed", attempts_count: attempt_number)
        delay = (2**attempt_number).seconds
        self.class.set(wait: delay).perform_later(event.id)
      end
    end
  end
end
