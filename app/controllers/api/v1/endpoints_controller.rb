# frozen_string_literal: true

module Api
  module V1
    class EndpointsController < ApplicationController
      include Authenticable

      before_action :authenticate_user!
      before_action -> { set_workspace_and_authorize! }, only: %i[index show]
      before_action -> { set_workspace_and_authorize!(:owner, :admin, :developer) }, only: %i[create update destroy]

      def index
        endpoints = current_workspace.endpoints.order(created_at: :desc).map { |ep| endpoint_payload(ep) }
        render json: { endpoints: endpoints }, status: :ok
      end

      def show
        endpoint = current_workspace.endpoints.find(params[:id])
        render json: { endpoint: endpoint_payload(endpoint) }, status: :ok
      end

      def create
        endpoint = current_workspace.endpoints.create!(endpoint_params)
        render json: { endpoint: endpoint_payload(endpoint, include_secret: true) }, status: :created
      rescue ActiveRecord::RecordInvalid => e
        render json: { error: "validation_error", message: e.record.errors.full_messages.join(", ") }, status: :unprocessable_entity
      end

      def update
        endpoint = current_workspace.endpoints.find(params[:id])
        endpoint.update!(endpoint_params)
        render json: { endpoint: endpoint_payload(endpoint) }, status: :ok
      rescue ActiveRecord::RecordInvalid => e
        render json: { error: "validation_error", message: e.record.errors.full_messages.join(", ") }, status: :unprocessable_entity
      end

      def destroy
        endpoint = current_workspace.endpoints.find(params[:id])
        endpoint.destroy!
        render json: { message: "Endpoint deleted" }, status: :ok
      end

      private

      def endpoint_params
        params.permit(:name, :target_url, :source_type, :is_active, :max_retries)
      end

      def endpoint_payload(endpoint, include_secret: false)
        data = {
          id: endpoint.id,
          name: endpoint.name,
          ingest_token: endpoint.ingest_token,
          target_url: endpoint.target_url,
          source_type: endpoint.source_type,
          is_active: endpoint.is_active,
          max_retries: endpoint.max_retries,
          created_at: endpoint.created_at
        }
        data[:signing_secret] = include_secret ? endpoint.signing_secret : mask_secret(endpoint.signing_secret)
        data
      end

      def mask_secret(secret)
        return "****" if secret.blank? || secret.length < 10

        "#{secret[0, 8]}...#{secret[-4, 4]}"
      end
    end
  end
end
