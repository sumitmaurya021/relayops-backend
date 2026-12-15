# frozen_string_literal: true

module Api
  module V1
    class ApiKeysController < ApplicationController
      include Authenticable

      before_action :authenticate_user!
      before_action -> { set_workspace_and_authorize!(:owner, :admin) }

      def index
        keys = current_workspace.api_keys.order(created_at: :desc).map do |k|
          {
            id: k.id,
            name: k.name,
            key_prefix: k.key_prefix,
            last_used_at: k.last_used_at,
            revoked_at: k.revoked_at,
            created_at: k.created_at
          }
        end

        render json: { api_keys: keys }, status: :ok
      end

      def create
        api_key = current_workspace.api_keys.create!(name: params.require(:name))
        render json: {
          api_key: {
            id: api_key.id,
            name: api_key.name,
            key_prefix: api_key.key_prefix,
            raw_key: api_key.raw_key,
            created_at: api_key.created_at
          }
        }, status: :created
      rescue ActiveRecord::RecordInvalid => e
        render json: { error: "validation_error", message: e.record.errors.full_messages.join(", ") }, status: :unprocessable_entity
      end

      def destroy
        api_key = current_workspace.api_keys.find(params[:id])
        api_key.revoke!
        render json: { message: "API key revoked" }, status: :ok
      end
    end
  end
end
