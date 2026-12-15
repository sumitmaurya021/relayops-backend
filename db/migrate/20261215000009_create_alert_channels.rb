# frozen_string_literal: true

class CreateAlertChannels < ActiveRecord::Migration[8.1]
  def change
    create_table :alert_channels, id: :uuid do |t|
      t.references :workspace, null: false, foreign_key: true, type: :uuid
      t.string :channel_type, null: false
      t.string :target, null: false
      t.boolean :is_active, null: false, default: true

      t.timestamps
    end

    add_index :alert_channels, %i[workspace_id is_active]
  end
end
