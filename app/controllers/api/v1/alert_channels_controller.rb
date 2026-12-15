# frozen_string_literal: true

module Api
  module V1
    class AlertChannelsController < ApplicationController
      include Authenticable

      before_action :authenticate_user!
      before_action -> { set_workspace_and_authorize! }, only: %i[index]
      before_action -> { set_workspace_and_authorize!(:owner, :admin) }, only: %i[create destroy]

      def index
        channels = current_workspace.alert_channels.order(created_at: :desc).map do |c|
          { id: c.id, channel_type: c.channel_type, target: c.target, is_active: c.is_active }
        end
        render json: { alert_channels: channels }, status: :ok
      end

      def create
        channel = current_workspace.alert_channels.create!(params.permit(:channel_type, :target, :is_active))
        render json: { alert_channel: { id: channel.id, channel_type: channel.channel_type, target: channel.target } }, status: :created
      rescue ActiveRecord::RecordInvalid => e
        render json: { error: "validation_error", message: e.record.errors.full_messages.join(", ") }, status: :unprocessable_entity
      end

      def destroy
        channel = current_workspace.alert_channels.find(params[:id])
        channel.destroy!
        render json: { message: "Alert channel removed" }, status: :ok
      end
    end
  end
end
