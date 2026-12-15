# frozen_string_literal: true

class CreateWebhookEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :webhook_events, id: :uuid do |t|
      t.references :workspace, null: false, foreign_key: true, type: :uuid
      t.references :endpoint, null: false, foreign_key: true, type: :uuid
      t.string :external_event_id
      t.string :event_type
      t.string :status, null: false, default: "pending"
      t.jsonb :headers, null: false, default: {}
      t.jsonb :payload, null: false, default: {}
      t.integer :attempts_count, null: false, default: 0
      t.datetime :received_at, null: false
      t.datetime :delivered_at

      t.timestamps
    end

    add_index :webhook_events, %i[workspace_id status received_at]
    add_index :webhook_events, %i[endpoint_id received_at]
    add_index :webhook_events, %i[endpoint_id external_event_id], unique: true, where: "external_event_id IS NOT NULL"
  end
end
