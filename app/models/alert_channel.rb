# frozen_string_literal: true

class AlertChannel < ApplicationRecord
  CHANNEL_TYPES = %w[slack].freeze

  belongs_to :workspace

  validates :channel_type, presence: true, inclusion: { in: CHANNEL_TYPES }
  validates :target, presence: true
  validates :is_active, inclusion: { in: [true, false] }
end
