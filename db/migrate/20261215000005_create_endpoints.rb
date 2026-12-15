# frozen_string_literal: true

class CreateEndpoints < ActiveRecord::Migration[8.1]
  def change
    create_table :endpoints, id: :uuid do |t|
      t.references :workspace, null: false, foreign_key: true, type: :uuid
      t.string :name, null: false
      t.string :ingest_token, null: false
      t.string :target_url, null: false
      t.string :signing_secret, null: false
      t.string :source_type, null: false, default: "custom"
      t.boolean :is_active, null: false, default: true
      t.integer :max_retries, null: false, default: 5

      t.timestamps
    end

    add_index :endpoints, :ingest_token, unique: true
    add_index :endpoints, %i[workspace_id is_active]
  end
end
