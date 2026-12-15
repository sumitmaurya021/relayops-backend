# frozen_string_literal: true

class CreateDeliveryAttempts < ActiveRecord::Migration[8.1]
  def change
    create_table :delivery_attempts, id: :uuid do |t|
      t.references :webhook_event, null: false, foreign_key: true, type: :uuid
      t.integer :attempt_number, null: false
      t.integer :response_status
      t.text :response_body
      t.integer :latency_ms
      t.text :error_message
      t.datetime :attempted_at, null: false

      t.timestamps
    end

    add_index :delivery_attempts, %i[webhook_event_id attempt_number], unique: true
  end
end
