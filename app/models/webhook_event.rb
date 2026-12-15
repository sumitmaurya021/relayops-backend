# frozen_string_literal: true

class WebhookEvent < ApplicationRecord
  STATUSES = %w[pending queued delivered failed dlq].freeze

  belongs_to :workspace
  belongs_to :endpoint
  has_many :delivery_attempts, dependent: :destroy

  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :received_at, presence: true
  validates :attempts_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :endpoint_belongs_to_workspace

  scope :for_workspace, ->(workspace_id) { where(workspace_id: workspace_id) }
  scope :in_dlq, -> { where(status: "dlq") }

  private

  def endpoint_belongs_to_workspace
    return if endpoint.blank? || workspace_id.blank?
    return if endpoint.workspace_id == workspace_id

    errors.add(:endpoint, "must belong to the same workspace")
  end
end
