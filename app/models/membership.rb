# frozen_string_literal: true

class Membership < ApplicationRecord
  ROLES = %w[owner admin developer viewer].freeze

  belongs_to :workspace
  belongs_to :user

  validates :role, presence: true, inclusion: { in: ROLES }
  validates :user_id, uniqueness: { scope: :workspace_id, message: "is already a member of this workspace" }
end
