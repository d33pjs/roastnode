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

ActiveRecord::Schema[8.1].define(version: 2026_11_30_120000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "activity_events", force: :cascade do |t|
    t.string "action", null: false
    t.bigint "actor_id"
    t.string "category", null: false
    t.datetime "created_at", null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "occurred_at", null: false
    t.bigint "subject_id"
    t.string "subject_type"
    t.datetime "updated_at", null: false
    t.string "visibility", null: false
    t.bigint "workspace_id"
    t.index ["actor_id"], name: "index_activity_events_on_actor_id"
    t.index ["occurred_at", "id"], name: "idx_activity_instance_time", where: "(workspace_id IS NULL)"
    t.index ["subject_type", "subject_id"], name: "idx_activity_subject"
    t.index ["visibility", "workspace_id", "occurred_at", "id"], name: "idx_activity_visibility_workspace_time"
    t.index ["workspace_id", "actor_id", "occurred_at", "id"], name: "idx_activity_workspace_actor_time"
    t.index ["workspace_id", "category", "occurred_at", "id"], name: "idx_activity_workspace_category_time"
    t.index ["workspace_id", "occurred_at", "id"], name: "idx_activity_workspace_time"
    t.index ["workspace_id"], name: "index_activity_events_on_workspace_id"
    t.check_constraint "subject_type IS NULL AND subject_id IS NULL OR subject_type IS NOT NULL AND subject_id IS NOT NULL", name: "activity_events_subject_pair"
    t.check_constraint "visibility::text = 'instance_admin'::text AND workspace_id IS NULL OR (visibility::text = ANY (ARRAY['workspace'::character varying::text, 'workspace_admin'::character varying::text])) AND workspace_id IS NOT NULL", name: "activity_events_visibility_scope"
  end

  create_table "beans", force: :cascade do |t|
    t.datetime "archived_at"
    t.decimal "bag_size_grams", precision: 10, scale: 2, null: false
    t.string "blend_percentage"
    t.string "blend_type", default: "unknown", null: false
    t.bigint "coffee_history_id", null: false
    t.string "coffee_origin_url"
    t.string "continent"
    t.string "country"
    t.string "country_of_manufacturer"
    t.datetime "created_at", null: false
    t.bigint "data_import_id"
    t.boolean "decaffeinated", default: false, null: false
    t.bigint "duplicated_from_bean_id"
    t.string "elevation"
    t.string "farm"
    t.string "farmer"
    t.datetime "finished_at"
    t.string "grind_state", default: "whole_bean", null: false
    t.string "harvested"
    t.string "import_source"
    t.string "import_source_id"
    t.string "manufacturer"
    t.string "name", null: false
    t.text "notes"
    t.date "opened_on"
    t.string "origin"
    t.bigint "primary_photo_attachment_id"
    t.string "process"
    t.text "public_note"
    t.integer "purchase_price_cents"
    t.string "purchase_source"
    t.string "purchase_url"
    t.date "purchased_on"
    t.integer "rating"
    t.jsonb "raw_import_data", default: {}, null: false
    t.string "region"
    t.decimal "remaining_grams", precision: 10, scale: 2, null: false
    t.date "roast_date"
    t.decimal "roast_degree", precision: 3, scale: 1
    t.string "roast_level"
    t.string "roast_type", default: "unknown", null: false
    t.string "roaster_name"
    t.text "tasting_notes"
    t.datetime "updated_at", null: false
    t.string "variety"
    t.bigint "workspace_id", null: false
    t.index ["coffee_history_id"], name: "index_beans_on_coffee_history_id"
    t.index ["data_import_id"], name: "index_beans_on_data_import_id"
    t.index ["duplicated_from_bean_id"], name: "index_beans_on_duplicated_from_bean_id"
    t.index ["primary_photo_attachment_id"], name: "index_beans_on_primary_photo_attachment_id"
    t.index ["workspace_id", "archived_at"], name: "index_beans_on_workspace_id_and_archived_at"
    t.index ["workspace_id", "finished_at"], name: "index_beans_on_workspace_id_and_finished_at"
    t.index ["workspace_id", "import_source", "import_source_id"], name: "idx_beans_import_identity", unique: true, where: "((import_source IS NOT NULL) AND (import_source_id IS NOT NULL))"
    t.index ["workspace_id"], name: "index_beans_on_workspace_id"
  end

  create_table "brew_preparation_tools", force: :cascade do |t|
    t.bigint "brew_id", null: false
    t.string "brew_method", default: "espresso", null: false
    t.datetime "created_at", null: false
    t.integer "position", default: 0, null: false
    t.bigint "preparation_tool_id"
    t.string "tool_name", null: false
    t.datetime "updated_at", null: false
    t.index ["brew_id", "position"], name: "index_brew_preparation_tools_on_brew_id_and_position"
    t.index ["brew_id"], name: "index_brew_preparation_tools_on_brew_id"
    t.index ["preparation_tool_id"], name: "index_brew_preparation_tools_on_preparation_tool_id"
  end

  create_table "brews", force: :cascade do |t|
    t.bigint "bean_id", null: false
    t.decimal "bean_weight_grams", precision: 8, scale: 2, null: false
    t.decimal "beverage_grams", precision: 8, scale: 2
    t.decimal "brew_temperature_celsius", precision: 5, scale: 2
    t.bigint "brewer_id"
    t.boolean "channeling"
    t.uuid "client_draft_key"
    t.string "coffee_amount_source", default: "measured", null: false
    t.decimal "coffee_spoons", precision: 8, scale: 2
    t.datetime "created_at", null: false
    t.string "cup_style"
    t.bigint "data_import_id"
    t.decimal "dose_grams", precision: 8, scale: 2
    t.integer "first_drip_seconds"
    t.boolean "flow_control_used"
    t.decimal "grams_per_coffee_spoon", precision: 8, scale: 2
    t.string "grind_setting"
    t.bigint "grinder_id"
    t.datetime "ground_at"
    t.decimal "ground_weight_grams", precision: 8, scale: 2
    t.string "import_source"
    t.string "import_source_id"
    t.integer "low_flow_start_seconds"
    t.decimal "machine_cups", precision: 8, scale: 2
    t.bigint "machine_id"
    t.string "method", default: "espresso", null: false
    t.text "notes"
    t.datetime "occurred_at", null: false
    t.integer "preinfusion_seconds"
    t.bigint "primary_photo_attachment_id"
    t.text "public_note"
    t.integer "rating"
    t.jsonb "raw_import_data", default: {}, null: false
    t.bigint "recipe_id"
    t.jsonb "recipe_snapshot", default: {}, null: false
    t.string "recipient_kind", default: "self", null: false
    t.string "recipient_name"
    t.bigint "recipient_user_id"
    t.string "retention_marker", default: "unknown", null: false
    t.string "taste_balance", default: "unknown", null: false
    t.integer "total_time_seconds"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.bigint "workspace_id", null: false
    t.index ["bean_id"], name: "index_brews_on_bean_id"
    t.index ["brewer_id"], name: "index_brews_on_brewer_id"
    t.index ["data_import_id"], name: "index_brews_on_data_import_id"
    t.index ["grinder_id"], name: "index_brews_on_grinder_id"
    t.index ["machine_id"], name: "index_brews_on_machine_id"
    t.index ["primary_photo_attachment_id"], name: "index_brews_on_primary_photo_attachment_id"
    t.index ["recipe_id"], name: "index_brews_on_recipe_id"
    t.index ["recipient_user_id"], name: "index_brews_on_recipient_user_id"
    t.index ["user_id"], name: "index_brews_on_user_id"
    t.index ["workspace_id", "import_source", "import_source_id"], name: "idx_brews_import_identity", unique: true, where: "((import_source IS NOT NULL) AND (import_source_id IS NOT NULL))"
    t.index ["workspace_id", "occurred_at"], name: "index_brews_on_workspace_id_and_occurred_at"
    t.index ["workspace_id"], name: "index_brews_on_workspace_id"
    t.check_constraint "recipient_kind::text = 'self'::text AND recipient_user_id IS NULL AND recipient_name IS NULL OR recipient_kind::text = 'household_member'::text AND recipient_user_id IS NOT NULL AND recipient_name IS NULL OR recipient_kind::text = 'guest'::text AND recipient_user_id IS NULL", name: "brews_recipient_shape"
    t.index ["workspace_id", "user_id", "client_draft_key"], name: "index_brews_on_client_draft_key", unique: true
  end

  create_table "coffee_histories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "workspace_id", null: false
    t.index ["workspace_id"], name: "index_coffee_histories_on_workspace_id"
  end

  create_table "cupping_requests", force: :cascade do |t|
    t.bigint "brew_id", null: false
    t.datetime "closed_at"
    t.datetime "created_at", null: false
    t.datetime "expiration_job_enqueued_at"
    t.datetime "expiration_job_enqueueing_at"
    t.text "feedback_comment"
    t.datetime "feedback_expires_at"
    t.string "last_guest_ip"
    t.datetime "opened_at"
    t.jsonb "snapshot", default: {}, null: false
    t.string "token", null: false
    t.string "token_digest", null: false
    t.datetime "updated_at", null: false
    t.bigint "workspace_id", null: false
    t.index ["brew_id"], name: "index_cupping_requests_on_brew_id", unique: true
    t.index ["feedback_expires_at"], name: "index_cupping_requests_on_open_expiration", where: "((opened_at IS NOT NULL) AND (closed_at IS NULL))"
    t.index ["token"], name: "index_cupping_requests_on_token", unique: true
    t.index ["token_digest"], name: "index_cupping_requests_on_token_digest", unique: true
    t.index ["workspace_id"], name: "index_cupping_requests_on_workspace_id"
    t.check_constraint "char_length(feedback_comment) <= 2000", name: "cupping_requests_comment_length"
  end

  create_table "data_imports", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "raw_payload", default: {}, null: false
    t.string "source", null: false
    t.string "status", default: "pending", null: false
    t.jsonb "summary", default: {}, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.jsonb "warnings", default: [], null: false
    t.bigint "workspace_id", null: false
    t.index ["user_id"], name: "index_data_imports_on_user_id"
    t.index ["workspace_id", "source", "created_at"], name: "index_data_imports_on_workspace_id_and_source_and_created_at"
    t.index ["workspace_id"], name: "index_data_imports_on_workspace_id"
  end

  create_table "equipment", force: :cascade do |t|
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.bigint "data_import_id"
    t.boolean "flow_control_enabled", default: false, null: false
    t.string "import_source"
    t.string "import_source_id"
    t.string "kind", null: false
    t.boolean "low_flow_start_enabled", default: false, null: false
    t.string "model"
    t.string "name", null: false
    t.text "notes"
    t.boolean "preinfusion_enabled", default: false, null: false
    t.bigint "primary_photo_attachment_id"
    t.text "public_note"
    t.jsonb "raw_import_data", default: {}, null: false
    t.datetime "updated_at", null: false
    t.bigint "workspace_id", null: false
    t.index ["data_import_id"], name: "index_equipment_on_data_import_id"
    t.index ["primary_photo_attachment_id"], name: "index_equipment_on_primary_photo_attachment_id"
    t.index ["workspace_id", "archived_at"], name: "index_equipment_on_workspace_id_and_archived_at"
    t.index ["workspace_id", "import_source", "import_source_id"], name: "idx_equipment_import_identity", unique: true, where: "((import_source IS NOT NULL) AND (import_source_id IS NOT NULL))"
    t.index ["workspace_id", "kind"], name: "index_equipment_on_workspace_id_and_kind"
    t.index ["workspace_id"], name: "index_equipment_on_workspace_id"
  end

  create_table "equipment_event_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "equipment_event_id", null: false
    t.bigint "equipment_id", null: false
    t.datetime "updated_at", null: false
    t.index ["equipment_event_id", "equipment_id"], name: "idx_on_equipment_event_id_equipment_id_22b5e78c10", unique: true
    t.index ["equipment_event_id"], name: "index_equipment_event_items_on_equipment_event_id"
    t.index ["equipment_id"], name: "index_equipment_event_items_on_equipment_id"
  end

  create_table "equipment_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "event_type", null: false
    t.string "event_types", default: [], null: false, array: true
    t.text "notes"
    t.datetime "occurred_at", null: false
    t.bigint "primary_photo_attachment_id"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.bigint "workspace_id", null: false
    t.index ["primary_photo_attachment_id"], name: "index_equipment_events_on_primary_photo_attachment_id"
    t.index ["user_id"], name: "index_equipment_events_on_user_id"
    t.index ["workspace_id", "event_type"], name: "index_equipment_events_on_workspace_id_and_event_type"
    t.index ["workspace_id", "occurred_at"], name: "index_equipment_events_on_workspace_id_and_occurred_at"
    t.index ["workspace_id"], name: "index_equipment_events_on_workspace_id"
  end

  create_table "external_coffees", force: :cascade do |t|
    t.string "acidity_balance", default: "unknown", null: false
    t.datetime "created_at", null: false
    t.string "currency", null: false
    t.string "drink_size"
    t.string "drink_type", null: false
    t.string "intensity", default: "unknown", null: false
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.text "notes"
    t.datetime "occurred_at", null: false
    t.string "place_location"
    t.string "place_name"
    t.integer "price_cents"
    t.bigint "primary_photo_attachment_id"
    t.text "public_note"
    t.integer "rating"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.bigint "workspace_id", null: false
    t.index ["primary_photo_attachment_id"], name: "index_external_coffees_on_primary_photo_attachment_id"
    t.index ["user_id"], name: "index_external_coffees_on_user_id"
    t.index ["workspace_id", "drink_type"], name: "index_external_coffees_on_workspace_id_and_drink_type"
    t.index ["workspace_id", "occurred_at"], name: "index_external_coffees_on_workspace_id_and_occurred_at"
    t.index ["workspace_id", "place_name"], name: "index_external_coffees_on_workspace_id_and_place_name"
    t.index ["workspace_id"], name: "index_external_coffees_on_workspace_id"
  end

  create_table "grinder_uses", force: :cascade do |t|
    t.bigint "workspace_id", null: false
    t.bigint "user_id", null: false
    t.bigint "bean_id", null: false
    t.bigint "grinder_id"
    t.string "method", null: false
    t.string "grind_setting"
    t.uuid "confirmation_key", null: false
    t.datetime "occurred_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["bean_id"], name: "index_grinder_uses_on_bean_id"
    t.index ["grinder_id"], name: "index_grinder_uses_on_grinder_id"
    t.index ["user_id"], name: "index_grinder_uses_on_user_id"
    t.index ["workspace_id", "grinder_id", "occurred_at"], name: "idx_on_workspace_id_grinder_id_occurred_at_9d56eb2979"
    t.index ["workspace_id", "user_id", "confirmation_key"], name: "index_grinder_uses_on_confirmation", unique: true
    t.index ["workspace_id"], name: "index_grinder_uses_on_workspace_id"
  end

  create_table "homepage_tokens", force: :cascade do |t|
    t.bigint "workspace_id", null: false
    t.string "name", null: false
    t.string "token_digest", null: false
    t.string "time_zone", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token_digest"], name: "index_homepage_tokens_on_token_digest", unique: true
    t.index ["workspace_id", "name"], name: "index_homepage_tokens_on_workspace_id_and_name", unique: true
  end

  create_table "household_invites", force: :cascade do |t|
    t.datetime "accepted_at"
    t.bigint "accepted_by_id"
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.string "email_address", null: false
    t.datetime "expires_at", null: false
    t.datetime "revoked_at"
    t.string "token", null: false
    t.string "token_digest", null: false
    t.datetime "updated_at", null: false
    t.bigint "workspace_id"
    t.index ["accepted_by_id"], name: "index_household_invites_on_accepted_by_id"
    t.index ["created_by_id"], name: "index_household_invites_on_created_by_id"
    t.index ["email_address"], name: "index_household_invites_on_email_address"
    t.index ["token"], name: "index_household_invites_on_token", unique: true
    t.index ["token_digest"], name: "index_household_invites_on_token_digest", unique: true
    t.index ["workspace_id"], name: "index_household_invites_on_workspace_id"
  end

  create_table "instance_backup_profiles", force: :cascade do |t|
    t.string "backup_kind", null: false
    t.datetime "created_at", null: false
    t.boolean "enabled", default: false, null: false
    t.datetime "last_enqueued_at"
    t.string "name", null: false
    t.integer "retention_count", default: 7, null: false
    t.string "schedule", default: "manual", null: false
    t.string "storage_path", default: "storage/instance_backups", null: false
    t.datetime "updated_at", null: false
    t.index ["backup_kind"], name: "index_instance_backup_profiles_on_backup_kind"
    t.index ["enabled", "schedule"], name: "index_instance_backup_profiles_on_enabled_and_schedule"
  end

  create_table "instance_backup_runs", force: :cascade do |t|
    t.string "backup_kind", null: false
    t.string "checksum_sha256"
    t.datetime "created_at", null: false
    t.text "error_message"
    t.string "file_path"
    t.bigint "file_size_bytes"
    t.datetime "finished_at"
    t.bigint "instance_backup_profile_id", null: false
    t.datetime "started_at"
    t.string "status", default: "queued", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_instance_backup_runs_on_created_at"
    t.index ["instance_backup_profile_id", "status"], name: "idx_on_instance_backup_profile_id_status_03322145f4"
    t.index ["instance_backup_profile_id"], name: "index_instance_backup_runs_on_instance_backup_profile_id"
  end

  create_table "inventory_adjustments", force: :cascade do |t|
    t.bigint "bean_id", null: false
    t.bigint "brew_id"
    t.datetime "created_at", null: false
    t.decimal "delta_grams", precision: 10, scale: 2, null: false
    t.text "note"
    t.datetime "occurred_at", null: false
    t.string "reason", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.bigint "workspace_id", null: false
    t.index ["bean_id"], name: "index_inventory_adjustments_on_bean_id"
    t.index ["brew_id"], name: "index_inventory_adjustments_on_brew_id"
    t.index ["user_id"], name: "index_inventory_adjustments_on_user_id"
    t.index ["workspace_id", "occurred_at"], name: "index_inventory_adjustments_on_workspace_id_and_occurred_at"
    t.index ["workspace_id"], name: "index_inventory_adjustments_on_workspace_id"
  end

  create_table "memberships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "role", default: "member", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.bigint "workspace_id", null: false
    t.index ["user_id", "workspace_id"], name: "index_memberships_on_user_id_and_workspace_id", unique: true
    t.index ["user_id"], name: "index_memberships_on_user_id"
    t.index ["workspace_id"], name: "index_memberships_on_workspace_id"
  end

  create_table "passkey_credentials", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "external_id", null: false
    t.datetime "last_used_at"
    t.string "nickname"
    t.text "public_key", null: false
    t.bigint "sign_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["external_id"], name: "index_passkey_credentials_on_external_id", unique: true
    t.index ["user_id"], name: "index_passkey_credentials_on_user_id"
  end

  create_table "preparation_tools", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "brew_method", default: "espresso", null: false
    t.datetime "created_at", null: false
    t.bigint "data_import_id"
    t.string "import_source"
    t.string "import_source_id"
    t.string "name", null: false
    t.text "notes"
    t.integer "position", default: 0, null: false
    t.bigint "primary_photo_attachment_id"
    t.text "public_note"
    t.jsonb "raw_import_data", default: {}, null: false
    t.datetime "updated_at", null: false
    t.bigint "workspace_id", null: false
    t.index ["data_import_id"], name: "index_preparation_tools_on_data_import_id"
    t.index ["primary_photo_attachment_id"], name: "index_preparation_tools_on_primary_photo_attachment_id"
    t.index ["workspace_id", "active", "position"], name: "idx_preparation_tools_workspace_active_position"
    t.index ["workspace_id", "brew_method", "active"], name: "idx_on_workspace_id_brew_method_active_63d2fd7955"
    t.index ["workspace_id", "import_source", "import_source_id"], name: "idx_preparation_tools_import_identity", unique: true, where: "((import_source IS NOT NULL) AND (import_source_id IS NOT NULL))"
    t.index ["workspace_id"], name: "index_preparation_tools_on_workspace_id"
  end

  create_table "public_bean_share_views", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address", null: false
    t.bigint "public_bean_share_id", null: false
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.datetime "viewed_at", null: false
    t.bigint "workspace_id", null: false
    t.index ["public_bean_share_id", "viewed_at", "id"], name: "idx_public_bean_share_views_recent"
    t.index ["public_bean_share_id"], name: "index_public_bean_share_views_on_public_bean_share_id"
    t.index ["workspace_id"], name: "index_public_bean_share_views_on_workspace_id"
  end

  create_table "public_bean_collections", force: :cascade do |t|
    t.bigint "workspace_id", null: false
    t.string "token", null: false
    t.string "token_digest", null: false
    t.string "title", null: false
    t.text "description"
    t.boolean "enabled", default: false, null: false
    t.string "mode", default: "selected", null: false
    t.jsonb "selected_share_ids", default: [], null: false
    t.jsonb "excluded_share_ids", default: [], null: false
    t.jsonb "representative_share_ids", default: [], null: false
    t.jsonb "snapshot", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "excluded_history_ids", default: [], null: false
    t.index ["token"], name: "index_public_bean_collections_on_token", unique: true
    t.index ["token_digest"], name: "index_public_bean_collections_on_token_digest", unique: true
    t.index ["workspace_id"], name: "index_public_bean_collections_on_workspace_id", unique: true
    t.check_constraint "mode::text = ANY (ARRAY['selected'::character varying, 'automatic'::character varying]::text[])", name: "public_bean_collection_mode"
  end

  create_table "public_bean_shares", force: :cascade do |t|
    t.bigint "bean_id", null: false
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.boolean "enabled", default: false, null: false
    t.string "password_digest"
    t.integer "selected_photo_attachment_ids", default: [], null: false, array: true
    t.jsonb "snapshot", default: {}, null: false
    t.string "title"
    t.string "token", null: false
    t.string "token_digest", null: false
    t.datetime "updated_at", null: false
    t.bigint "updated_by_id", null: false
    t.integer "views_count", default: 0, null: false
    t.bigint "workspace_id", null: false
    t.index ["bean_id"], name: "index_public_bean_shares_on_bean_id", unique: true
    t.index ["created_by_id"], name: "index_public_bean_shares_on_created_by_id"
    t.index ["token"], name: "index_public_bean_shares_on_token", unique: true
    t.index ["token_digest"], name: "index_public_bean_shares_on_token_digest", unique: true
    t.index ["updated_by_id"], name: "index_public_bean_shares_on_updated_by_id"
    t.index ["workspace_id", "enabled"], name: "index_public_bean_shares_on_workspace_id_and_enabled"
    t.index ["workspace_id"], name: "index_public_bean_shares_on_workspace_id"
    t.integer "public_price_cents"
    t.string "public_price_currency"
    t.date "public_price_recorded_on"
    t.check_constraint "public_price_cents IS NULL OR public_price_cents >= 0", name: "public_bean_share_price_nonnegative"
  end

  create_table "public_brew_share_views", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address", null: false
    t.bigint "public_brew_share_id", null: false
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.datetime "viewed_at", null: false
    t.bigint "workspace_id", null: false
    t.index ["public_brew_share_id", "viewed_at", "id"], name: "idx_public_brew_share_views_recent"
    t.index ["public_brew_share_id"], name: "index_public_brew_share_views_on_public_brew_share_id"
    t.index ["workspace_id"], name: "index_public_brew_share_views_on_workspace_id"
  end

  create_table "public_brew_shares", force: :cascade do |t|
    t.bigint "brew_id", null: false
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.boolean "enabled", default: false, null: false
    t.string "password_digest"
    t.integer "selected_photo_attachment_ids", default: [], null: false, array: true
    t.jsonb "snapshot", default: {}, null: false
    t.string "title"
    t.string "token", null: false
    t.string "token_digest", null: false
    t.datetime "updated_at", null: false
    t.bigint "updated_by_id", null: false
    t.integer "views_count", default: 0, null: false
    t.bigint "workspace_id", null: false
    t.index ["brew_id"], name: "index_public_brew_shares_on_brew_id", unique: true
    t.index ["created_by_id"], name: "index_public_brew_shares_on_created_by_id"
    t.index ["token"], name: "index_public_brew_shares_on_token", unique: true
    t.index ["token_digest"], name: "index_public_brew_shares_on_token_digest", unique: true
    t.index ["updated_by_id"], name: "index_public_brew_shares_on_updated_by_id"
    t.index ["workspace_id", "enabled"], name: "index_public_brew_shares_on_workspace_id_and_enabled"
    t.index ["workspace_id"], name: "index_public_brew_shares_on_workspace_id"
  end

  create_table "public_recipe_shares", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.boolean "enabled", default: false, null: false
    t.string "password_digest"
    t.bigint "recipe_id", null: false
    t.integer "selected_photo_attachment_ids", default: [], null: false, array: true
    t.jsonb "snapshot", default: {}, null: false
    t.string "title"
    t.string "token", null: false
    t.string "token_digest", null: false
    t.datetime "updated_at", null: false
    t.bigint "updated_by_id", null: false
    t.bigint "workspace_id", null: false
    t.index ["created_by_id"], name: "index_public_recipe_shares_on_created_by_id"
    t.index ["recipe_id"], name: "index_public_recipe_shares_on_recipe_id", unique: true
    t.index ["token"], name: "index_public_recipe_shares_on_token", unique: true
    t.index ["token_digest"], name: "index_public_recipe_shares_on_token_digest", unique: true
    t.index ["updated_by_id"], name: "index_public_recipe_shares_on_updated_by_id"
    t.index ["workspace_id", "enabled"], name: "index_public_recipe_shares_on_workspace_id_and_enabled"
    t.index ["workspace_id"], name: "index_public_recipe_shares_on_workspace_id"
  end

  create_table "recipes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.string "method", default: "espresso", null: false
    t.bigint "primary_photo_attachment_id"
    t.jsonb "profile", default: {}, null: false
    t.bigint "source_brew_id"
    t.jsonb "source_snapshot", default: {}, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "workspace_id", null: false
    t.index ["created_by_id"], name: "index_recipes_on_created_by_id"
    t.index ["primary_photo_attachment_id"], name: "index_recipes_on_primary_photo_attachment_id"
    t.index ["source_brew_id"], name: "index_recipes_on_source_brew_id"
    t.index ["workspace_id", "method", "created_at"], name: "index_recipes_on_workspace_id_and_method_and_created_at"
    t.index ["workspace_id"], name: "index_recipes_on_workspace_id"
  end

  create_table "record_links", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "kind", default: "info", null: false
    t.string "label", null: false
    t.bigint "linkable_id", null: false
    t.string "linkable_type", null: false
    t.integer "position", default: 0, null: false
    t.datetime "updated_at", null: false
    t.string "url", null: false
    t.string "visibility", default: "private", null: false
    t.bigint "workspace_id", null: false
    t.index ["linkable_type", "linkable_id"], name: "index_record_links_on_linkable"
    t.index ["workspace_id", "linkable_type", "linkable_id", "position"], name: "idx_record_links_workspace_linkable_position"
    t.index ["workspace_id"], name: "index_record_links_on_workspace_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.bigint "active_workspace_id"
    t.datetime "created_at", null: false
    t.string "default_brew_focus_field", default: "bean_weight_grams", null: false
    t.string "default_landing_screen", default: "dashboard", null: false
    t.string "display_name"
    t.string "email_address", null: false
    t.jsonb "enabled_brew_methods", default: ["espresso", "quick_drip"], null: false
    t.decimal "grams_per_coffee_spoon", precision: 6, scale: 2
    t.jsonb "hidden_brew_field_names", default: [], null: false
    t.boolean "instance_admin", default: false, null: false
    t.string "number_format", default: "comma_decimal", null: false
    t.boolean "passkey_second_factor_enabled", default: false, null: false
    t.string "password_digest", null: false
    t.string "theme", default: "light", null: false
    t.string "time_format", default: "european_24h_seconds", null: false
    t.string "time_zone", default: "Europe/Berlin", null: false
    t.datetime "updated_at", null: false
    t.string "webauthn_user_id"
    t.index ["active_workspace_id"], name: "index_users_on_active_workspace_id"
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["webauthn_user_id"], name: "index_users_on_webauthn_user_id", unique: true
  end

  create_table "workspace_invites", force: :cascade do |t|
    t.datetime "accepted_at"
    t.bigint "accepted_by_id"
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.string "email_address"
    t.datetime "expires_at", null: false
    t.datetime "revoked_at"
    t.string "role", default: "member", null: false
    t.string "token", null: false
    t.string "token_digest", null: false
    t.datetime "updated_at", null: false
    t.bigint "workspace_id", null: false
    t.index ["accepted_by_id"], name: "index_workspace_invites_on_accepted_by_id"
    t.index ["created_by_id"], name: "index_workspace_invites_on_created_by_id"
    t.index ["token"], name: "index_workspace_invites_on_token", unique: true
    t.index ["token_digest"], name: "index_workspace_invites_on_token_digest", unique: true
    t.index ["workspace_id"], name: "index_workspace_invites_on_workspace_id"
  end

  create_table "workspaces", force: :cascade do |t|
    t.string "buy_me_a_coffee_display_mode", default: "link", null: false
    t.string "buy_me_a_coffee_slug"
    t.string "buy_me_a_coffee_text"
    t.string "buy_me_a_coffee_url"
    t.datetime "created_at", null: false
    t.string "default_currency", default: "EUR", null: false
    t.string "kind", default: "household", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "activity_events", "users", column: "actor_id", on_delete: :nullify
  add_foreign_key "activity_events", "workspaces", on_delete: :cascade
  add_foreign_key "beans", "beans", column: "duplicated_from_bean_id"
  add_foreign_key "beans", "coffee_histories"
  add_foreign_key "beans", "data_imports"
  add_foreign_key "beans", "workspaces"
  add_foreign_key "brew_preparation_tools", "brews"
  add_foreign_key "brew_preparation_tools", "preparation_tools"
  add_foreign_key "brews", "beans"
  add_foreign_key "brews", "data_imports"
  add_foreign_key "brews", "equipment", column: "brewer_id"
  add_foreign_key "brews", "equipment", column: "grinder_id"
  add_foreign_key "brews", "equipment", column: "machine_id"
  add_foreign_key "brews", "recipes"
  add_foreign_key "brews", "users"
  add_foreign_key "brews", "users", column: "recipient_user_id"
  add_foreign_key "brews", "workspaces"
  add_foreign_key "coffee_histories", "workspaces"
  add_foreign_key "cupping_requests", "brews"
  add_foreign_key "cupping_requests", "workspaces"
  add_foreign_key "data_imports", "users"
  add_foreign_key "data_imports", "workspaces"
  add_foreign_key "equipment", "data_imports"
  add_foreign_key "equipment", "workspaces"
  add_foreign_key "equipment_event_items", "equipment"
  add_foreign_key "equipment_event_items", "equipment_events"
  add_foreign_key "equipment_events", "users"
  add_foreign_key "equipment_events", "workspaces"
  add_foreign_key "external_coffees", "active_storage_attachments", column: "primary_photo_attachment_id"
  add_foreign_key "external_coffees", "users"
  add_foreign_key "external_coffees", "workspaces"
  add_foreign_key "grinder_uses", "beans"
  add_foreign_key "grinder_uses", "equipment", column: "grinder_id"
  add_foreign_key "grinder_uses", "users"
  add_foreign_key "grinder_uses", "workspaces"
  add_foreign_key "homepage_tokens", "workspaces"
  add_foreign_key "household_invites", "users", column: "accepted_by_id"
  add_foreign_key "household_invites", "users", column: "created_by_id"
  add_foreign_key "household_invites", "workspaces"
  add_foreign_key "instance_backup_runs", "instance_backup_profiles"
  add_foreign_key "inventory_adjustments", "beans"
  add_foreign_key "inventory_adjustments", "brews"
  add_foreign_key "inventory_adjustments", "users"
  add_foreign_key "inventory_adjustments", "workspaces"
  add_foreign_key "memberships", "users"
  add_foreign_key "memberships", "workspaces"
  add_foreign_key "passkey_credentials", "users"
  add_foreign_key "preparation_tools", "data_imports"
  add_foreign_key "preparation_tools", "workspaces"
  add_foreign_key "public_bean_share_views", "public_bean_shares"
  add_foreign_key "public_bean_share_views", "workspaces"
  add_foreign_key "public_bean_collections", "workspaces"
  add_foreign_key "public_bean_shares", "beans"
  add_foreign_key "public_bean_shares", "users", column: "created_by_id"
  add_foreign_key "public_bean_shares", "users", column: "updated_by_id"
  add_foreign_key "public_bean_shares", "workspaces"
  add_foreign_key "public_brew_share_views", "public_brew_shares"
  add_foreign_key "public_brew_share_views", "workspaces"
  add_foreign_key "public_brew_shares", "brews"
  add_foreign_key "public_brew_shares", "users", column: "created_by_id"
  add_foreign_key "public_brew_shares", "users", column: "updated_by_id"
  add_foreign_key "public_brew_shares", "workspaces"
  add_foreign_key "public_recipe_shares", "recipes"
  add_foreign_key "public_recipe_shares", "users", column: "created_by_id"
  add_foreign_key "public_recipe_shares", "users", column: "updated_by_id"
  add_foreign_key "public_recipe_shares", "workspaces"
  add_foreign_key "recipes", "brews", column: "source_brew_id", on_delete: :nullify
  add_foreign_key "recipes", "users", column: "created_by_id"
  add_foreign_key "recipes", "workspaces"
  add_foreign_key "record_links", "workspaces"
  add_foreign_key "sessions", "users"
  add_foreign_key "users", "workspaces", column: "active_workspace_id"
  add_foreign_key "workspace_invites", "users", column: "accepted_by_id"
  add_foreign_key "workspace_invites", "users", column: "created_by_id"
  add_foreign_key "workspace_invites", "workspaces"
end
