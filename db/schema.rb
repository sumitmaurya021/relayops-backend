# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_15_000010) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pgcrypto"

  create_table "alert_channels", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "workspace_id", null: false
    t.string "channel_type", null: false
    t.string "target", null: false
    t.boolean "is_active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["workspace_id", "is_active"], name: "index_alert_channels_on_workspace_id_and_is_active"
    t.index ["workspace_id"], name: "index_alert_channels_on_workspace_id"
  end

  create_table "api_keys", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "workspace_id", null: false
    t.string "name", null: false
    t.string "key_prefix", null: false
    t.string "key_digest", null: false
    t.datetime "last_used_at"
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key_digest"], name: "index_api_keys_on_key_digest", unique: true
    t.index ["workspace_id", "revoked_at"], name: "index_api_keys_on_workspace_id_and_revoked_at"
    t.index ["workspace_id"], name: "index_api_keys_on_workspace_id"
  end

  create_table "delivery_attempts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "webhook_event_id", null: false
    t.integer "attempt_number", null: false
    t.integer "response_status"
    t.text "response_body"
    t.integer "latency_ms"
    t.text "error_message"
    t.datetime "attempted_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["webhook_event_id", "attempt_number"], name: "index_delivery_attempts_on_webhook_event_id_and_attempt_number", unique: true
    t.index ["webhook_event_id"], name: "index_delivery_attempts_on_webhook_event_id"
  end

  create_table "endpoints", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "workspace_id", null: false
    t.string "name", null: false
    t.string "ingest_token", null: false
    t.string "target_url", null: false
    t.string "signing_secret", null: false
    t.string "source_type", default: "custom", null: false
    t.boolean "is_active", default: true, null: false
    t.integer "max_retries", default: 5, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ingest_token"], name: "index_endpoints_on_ingest_token", unique: true
    t.index ["workspace_id", "is_active"], name: "index_endpoints_on_workspace_id_and_is_active"
    t.index ["workspace_id"], name: "index_endpoints_on_workspace_id"
  end

  create_table "memberships", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "workspace_id", null: false
    t.uuid "user_id", null: false
    t.string "role", default: "developer", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_memberships_on_user_id"
    t.index ["workspace_id", "user_id"], name: "index_memberships_on_workspace_id_and_user_id", unique: true
    t.index ["workspace_id"], name: "index_memberships_on_workspace_id"
  end

  create_table "subscriptions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "workspace_id", null: false
    t.string "provider", default: "paddle", null: false
    t.string "external_subscription_id", null: false
    t.string "plan_tier", default: "free", null: false
    t.string "status", default: "active", null: false
    t.datetime "current_period_end"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["external_subscription_id"], name: "index_subscriptions_on_external_subscription_id", unique: true
    t.index ["workspace_id", "status"], name: "index_subscriptions_on_workspace_id_and_status"
    t.index ["workspace_id"], name: "index_subscriptions_on_workspace_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "email", null: false
    t.string "name", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  create_table "webhook_events", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "workspace_id", null: false
    t.uuid "endpoint_id", null: false
    t.string "external_event_id"
    t.string "event_type"
    t.string "status", default: "pending", null: false
    t.jsonb "headers", default: {}, null: false
    t.jsonb "payload", default: {}, null: false
    t.integer "attempts_count", default: 0, null: false
    t.datetime "received_at", null: false
    t.datetime "delivered_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["endpoint_id", "external_event_id"], name: "index_webhook_events_on_endpoint_id_and_external_event_id", unique: true, where: "(external_event_id IS NOT NULL)"
    t.index ["endpoint_id", "received_at"], name: "index_webhook_events_on_endpoint_id_and_received_at"
    t.index ["endpoint_id"], name: "index_webhook_events_on_endpoint_id"
    t.index ["workspace_id", "status", "received_at"], name: "idx_on_workspace_id_status_received_at_97db8dd961"
    t.index ["workspace_id"], name: "index_webhook_events_on_workspace_id"
  end

  create_table "workspaces", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "plan_tier", default: "free", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_workspaces_on_slug", unique: true
  end

  add_foreign_key "alert_channels", "workspaces"
  add_foreign_key "api_keys", "workspaces"
  add_foreign_key "delivery_attempts", "webhook_events"
  add_foreign_key "endpoints", "workspaces"
  add_foreign_key "memberships", "users"
  add_foreign_key "memberships", "workspaces"
  add_foreign_key "subscriptions", "workspaces"
  add_foreign_key "webhook_events", "endpoints"
  add_foreign_key "webhook_events", "workspaces"
end
