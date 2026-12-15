# frozen_string_literal: true

module Api
  module V1
    class EventsController < ApplicationController
      include Authenticable

      before_action :authenticate_user!
      before_action -> { set_workspace_and_authorize! }, only: %i[index show]
      before_action -> { set_workspace_and_authorize!(:owner, :admin, :developer) }, only: %i[replay]

      def index
        scope = current_workspace.webhook_events.order(received_at: :desc)
        scope = scope.where(status: params[:status]) if params[:status].present?
        scope = scope.where(endpoint_id: params[:endpoint_id]) if params[:endpoint_id].present?

        events = scope.limit(50).map { |e| event_summary(e) }
        render json: { events: events }, status: :ok
      end

      def show
        event = current_workspace.webhook_events.includes(:delivery_attempts).find(params[:id])
        attempts = event.delivery_attempts.order(attempt_number: :asc).map do |a|
          {
            id: a.id,
            attempt_number: a.attempt_number,
            response_status: a.response_status,
            response_body: a.response_body,
            latency_ms: a.latency_ms,
            error_message: a.error_message,
            attempted_at: a.attempted_at
          }
        end

        render json: {
          event: event_summary(event).merge(
            headers: event.headers,
            payload: event.payload,
            delivery_attempts: attempts
          )
        }, status: :ok
      end

      def replay
        event = current_workspace.webhook_events.find(params[:id])
        event.update!(status: "queued")
        WebhookDeliveryJob.perform_later(event.id)

        render json: { event_id: event.id, status: event.status, message: "Event queued for replay" }, status: :accepted
      end

      private

      def event_summary(event)
        {
          id: event.id,
          endpoint_id: event.endpoint_id,
          external_event_id: event.external_event_id,
          event_type: event.event_type,
          status: event.status,
          attempts_count: event.attempts_count,
          received_at: event.received_at,
          delivered_at: event.delivered_at
        }
      end
    end
  end
end
