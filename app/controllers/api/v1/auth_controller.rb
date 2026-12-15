# frozen_string_literal: true

module Api
  module V1
    class AuthController < ApplicationController
      include Authenticable

      before_action :authenticate_user!, only: [:me]

      def register
        user = nil
        workspace = nil

        ActiveRecord::Base.transaction do
          user = User.create!(register_user_params)
          workspace = Workspace.create!(
            name: params.require(:workspace_name),
            slug: generate_unique_slug(params.require(:workspace_name))
          )
          Membership.create!(workspace: workspace, user: user, role: "owner")
        end

        token = JwtService.encode(user_id: user.id)
        render json: {
          token: token,
          user: user_payload(user),
          workspace: { id: workspace.id, name: workspace.name, slug: workspace.slug, plan_tier: workspace.plan_tier }
        }, status: :created
      rescue ActiveRecord::RecordInvalid => e
        render json: { error: "validation_error", message: e.record.errors.full_messages.join(", ") }, status: :unprocessable_entity
      end

      def login
        email = params.require(:email).to_s.strip.downcase
        password = params.require(:password).to_s

        user = User.find_by(email: email)
        unless user&.authenticate(password)
          return render json: { error: "unauthorized", message: "Invalid email or password" }, status: :unauthorized
        end

        token = JwtService.encode(user_id: user.id)
        render json: { token: token, user: user_payload(user) }, status: :ok
      end

      def me
        workspaces = current_user.memberships.includes(:workspace).map do |m|
          { id: m.workspace.id, name: m.workspace.name, slug: m.workspace.slug, role: m.role, plan_tier: m.workspace.plan_tier }
        end

        render json: { user: user_payload(current_user), workspaces: workspaces }, status: :ok
      end

      private

      def register_user_params
        params.permit(:name, :email, :password)
      end

      def user_payload(user)
        { id: user.id, name: user.name, email: user.email }
      end

      def generate_unique_slug(name)
        base = name.to_s.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/\A-|-\z/, "")
        base = "workspace" if base.blank?
        "#{base}-#{SecureRandom.hex(3)}"
      end
    end
  end
end
