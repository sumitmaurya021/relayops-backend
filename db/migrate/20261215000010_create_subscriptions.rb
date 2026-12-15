# frozen_string_literal: true

class CreateSubscriptions < ActiveRecord::Migration[8.1]
  def change
    create_table :subscriptions, id: :uuid do |t|
      t.references :workspace, null: false, foreign_key: true, type: :uuid
      t.string :provider, null: false, default: "paddle"
      t.string :external_subscription_id, null: false
      t.string :plan_tier, null: false, default: "free"
      t.string :status, null: false, default: "active"
      t.datetime :current_period_end

      t.timestamps
    end

    add_index :subscriptions, :external_subscription_id, unique: true
    add_index :subscriptions, %i[workspace_id status]
  end
end
