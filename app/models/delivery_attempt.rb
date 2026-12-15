# frozen_string_literal: true

class DeliveryAttempt < ApplicationRecord
  belongs_to :webhook_event

  validates :attempt_number, presence: true, numericality: { only_integer: true, greater_than: 0 },
                             uniqueness: { scope: :webhook_event_id }
  validates :attempted_at, presence: true
end
