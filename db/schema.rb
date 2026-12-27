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

ActiveRecord::Schema[8.1].define(version: 2026_12_27_000001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "analytics_events", force: :cascade do |t|
    t.string "event_type", null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "occurred_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_type"], name: "index_analytics_events_on_event_type"
    t.index ["occurred_at"], name: "index_analytics_events_on_occurred_at"
  end

  create_table "audit_logs", force: :cascade do |t|
    t.string "auditable_type"
    t.bigint "auditable_id"
    t.string "actor_email"
    t.string "action", null: false
    t.jsonb "metadata", default: {}, null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.index ["action"], name: "index_audit_logs_on_action"
    t.index ["actor_email"], name: "index_audit_logs_on_actor_email"
    t.index ["auditable_type", "auditable_id", "created_at"], name: "index_audit_logs_on_auditable_and_created_at"
    t.index ["auditable_type", "auditable_id"], name: "index_audit_logs_on_auditable"
    t.index ["created_at"], name: "index_audit_logs_on_created_at"
  end

  create_table "emotional_snapshots", force: :cascade do |t|
    t.bigint "letter_id", null: false
    t.integer "happiness_level", null: false
    t.integer "anxiety_level", null: false
    t.integer "motivation_level", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["letter_id"], name: "index_emotional_snapshots_on_letter_id"
  end

  create_table "good_job_batches", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "description"
    t.jsonb "serialized_properties"
    t.text "on_finish"
    t.text "on_success"
    t.text "on_discard"
    t.text "callback_queue_name"
    t.integer "callback_priority"
    t.datetime "enqueued_at"
    t.datetime "discarded_at"
    t.datetime "finished_at"
    t.datetime "jobs_finished_at"
  end

  create_table "good_job_executions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "active_job_id", null: false
    t.text "job_class"
    t.text "queue_name"
    t.jsonb "serialized_params"
    t.datetime "scheduled_at"
    t.datetime "finished_at"
    t.text "error"
    t.integer "error_event", limit: 2
    t.text "error_backtrace", array: true
    t.uuid "process_id"
    t.interval "duration"
    t.index ["active_job_id", "created_at"], name: "index_good_job_executions_on_active_job_id_and_created_at"
    t.index ["process_id", "created_at"], name: "index_good_job_executions_on_process_id_and_created_at"
  end

  create_table "good_job_processes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "state"
    t.integer "lock_type", limit: 2
  end

  create_table "good_job_settings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "key"
    t.jsonb "value"
    t.index ["key"], name: "index_good_job_settings_on_key", unique: true
  end

  create_table "good_jobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "queue_name"
    t.integer "priority"
    t.jsonb "serialized_params"
    t.datetime "scheduled_at"
    t.datetime "performed_at"
    t.datetime "finished_at"
    t.text "error"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "active_job_id"
    t.text "concurrency_key"
    t.text "cron_key"
    t.uuid "retried_good_job_id"
    t.datetime "cron_at"
    t.uuid "batch_id"
    t.uuid "batch_callback_id"
    t.boolean "is_discrete"
    t.integer "executions_count"
    t.text "job_class"
    t.integer "error_event", limit: 2
    t.text "labels", array: true
    t.uuid "locked_by_id"
    t.datetime "locked_at"
    t.integer "lock_type", limit: 2
    t.index ["active_job_id", "created_at"], name: "index_good_jobs_on_active_job_id_and_created_at"
    t.index ["batch_callback_id"], name: "index_good_jobs_on_batch_callback_id", where: "(batch_callback_id IS NOT NULL)"
    t.index ["batch_id"], name: "index_good_jobs_on_batch_id", where: "(batch_id IS NOT NULL)"
    t.index ["concurrency_key", "created_at"], name: "index_good_jobs_on_concurrency_key_and_created_at"
    t.index ["concurrency_key"], name: "index_good_jobs_on_concurrency_key_when_unfinished", where: "(finished_at IS NULL)"
    t.index ["created_at"], name: "index_good_jobs_on_created_at"
    t.index ["cron_key", "created_at"], name: "index_good_jobs_on_cron_key_and_created_at_cond", where: "(cron_key IS NOT NULL)"
    t.index ["cron_key", "cron_at"], name: "index_good_jobs_on_cron_key_and_cron_at_cond", unique: true, where: "(cron_key IS NOT NULL)"
    t.index ["finished_at"], name: "index_good_jobs_jobs_on_finished_at_only", where: "(finished_at IS NOT NULL)"
    t.index ["finished_at"], name: "index_good_jobs_on_discarded", order: :desc, where: "((finished_at IS NOT NULL) AND (error IS NOT NULL))"
    t.index ["id"], name: "index_good_jobs_on_unfinished_or_errored", where: "((finished_at IS NULL) OR (error IS NOT NULL))"
    t.index ["job_class"], name: "index_good_jobs_on_job_class"
    t.index ["labels"], name: "index_good_jobs_on_labels", where: "(labels IS NOT NULL)", using: :gin
    t.index ["locked_by_id"], name: "index_good_jobs_on_locked_by_id", where: "(locked_by_id IS NOT NULL)"
    t.index ["priority", "created_at"], name: "index_good_job_jobs_for_candidate_lookup", where: "(finished_at IS NULL)"
    t.index ["priority", "created_at"], name: "index_good_jobs_jobs_on_priority_created_at_when_unfinished", order: { priority: "DESC NULLS LAST" }, where: "(finished_at IS NULL)"
    t.index ["priority", "scheduled_at", "id"], name: "index_good_jobs_for_candidate_dequeue_unlocked", where: "((finished_at IS NULL) AND (locked_by_id IS NULL))"
    t.index ["priority", "scheduled_at", "id"], name: "index_good_jobs_on_priority_scheduled_at_unfinished", where: "(finished_at IS NULL)"
    t.index ["priority", "scheduled_at"], name: "index_good_jobs_on_priority_scheduled_at_unfinished_unlocked", where: "((finished_at IS NULL) AND (locked_by_id IS NULL))"
    t.index ["queue_name", "scheduled_at", "id"], name: "index_good_jobs_on_queue_name_priority_scheduled_at_unfinished", where: "(finished_at IS NULL)"
    t.index ["queue_name", "scheduled_at"], name: "index_good_jobs_on_queue_name_and_scheduled_at", where: "(finished_at IS NULL)"
    t.index ["queue_name"], name: "index_good_jobs_on_queue_name"
    t.index ["scheduled_at", "queue_name"], name: "index_good_jobs_on_scheduled_at_and_queue_name"
    t.index ["scheduled_at"], name: "index_good_jobs_on_scheduled_at", where: "(finished_at IS NULL)"
  end

  create_table "identities", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "provider", null: false
    t.string "uid", null: false
    t.string "email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["provider", "uid"], name: "index_identities_on_provider_and_uid", unique: true
    t.index ["user_id", "provider"], name: "index_identities_on_user_id_and_provider", unique: true
    t.index ["user_id"], name: "index_identities_on_user_id"
  end

  create_table "inspirations", force: :cascade do |t|
    t.string "slug", null: false
    t.jsonb "text", default: {}, null: false
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active", "position"], name: "index_inspirations_on_active_and_position"
    t.index ["slug"], name: "index_inspirations_on_slug", unique: true
  end

  create_table "letter_question_answers", force: :cascade do |t|
    t.bigint "letter_id", null: false
    t.bigint "special_date_question_id"
    t.string "question_slug", null: false
    t.string "question_type", null: false
    t.text "question_snapshot", null: false
    t.text "answer", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["letter_id", "position"], name: "index_letter_question_answers_on_letter_id_and_position"
    t.index ["letter_id", "special_date_question_id"], name: "index_letter_question_answers_unique_per_question", unique: true, where: "(special_date_question_id IS NOT NULL)"
    t.index ["letter_id"], name: "index_letter_question_answers_on_letter_id"
    t.index ["special_date_question_id"], name: "index_letter_question_answers_on_special_date_question_id"
  end

  create_table "letters", force: :cascade do |t|
    t.string "email", null: false
    t.string "title"
    t.text "content", null: false
    t.datetime "scheduled_at", null: false
    t.datetime "delivered_at"
    t.datetime "opened_at"
    t.datetime "queued_at"
    t.string "status", default: "pending", null: false
    t.string "timezone", default: "UTC", null: false
    t.integer "reveal_happiness"
    t.integer "reveal_anxiety"
    t.integer "reveal_motivation"
    t.string "language", default: "en", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "stamp_id"
    t.bigint "special_date_id"
    t.text "note"
    t.string "recipient_email"
    t.text "recipient_name"
    t.text "sender_name"
    t.datetime "recipient_archived_at"
    t.index ["email"], name: "index_letters_on_email"
    t.index ["recipient_email", "status", "delivered_at"], name: "index_letters_on_recipient_email_status_delivered_at"
    t.index ["recipient_email"], name: "index_letters_on_recipient_email"
    t.index ["scheduled_at"], name: "index_letters_on_scheduled_at"
    t.index ["special_date_id"], name: "index_letters_on_special_date_id"
    t.index ["stamp_id"], name: "index_letters_on_stamp_id"
    t.index ["status"], name: "index_letters_on_status"
  end

  create_table "oauth_states", force: :cascade do |t|
    t.string "state_digest", null: false
    t.string "provider", null: false
    t.string "code_verifier", null: false
    t.string "purpose", default: "login", null: false
    t.bigint "user_id"
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_oauth_states_on_expires_at"
    t.index ["state_digest"], name: "index_oauth_states_on_state_digest", unique: true
    t.index ["user_id"], name: "index_oauth_states_on_user_id"
  end

  create_table "predictions", force: :cascade do |t|
    t.bigint "letter_id", null: false
    t.string "category", null: false
    t.text "prediction", null: false
    t.text "reality"
    t.boolean "matched"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["letter_id"], name: "index_predictions_on_letter_id"
  end

  create_table "session_tokens", force: :cascade do |t|
    t.string "email", null: false
    t.string "token", null: false
    t.datetime "expires_at", null: false
    t.datetime "used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_session_tokens_on_email"
    t.index ["token"], name: "index_session_tokens_on_token", unique: true
  end

  create_table "special_date_email_templates", force: :cascade do |t|
    t.bigint "special_date_id", null: false
    t.string "locale", limit: 10, null: false
    t.string "subject", null: false
    t.string "preheader", null: false
    t.string "heading", null: false
    t.text "body", null: false
    t.string "cta_text", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["special_date_id", "locale"], name: "index_sd_email_templates_on_sd_id_and_locale", unique: true
    t.index ["special_date_id"], name: "index_special_date_email_templates_on_special_date_id"
  end

  create_table "special_date_questions", force: :cascade do |t|
    t.bigint "special_date_id", null: false
    t.string "slug", null: false
    t.jsonb "question", default: {}, null: false
    t.string "question_type", default: "textarea", null: false
    t.jsonb "options", default: [], null: false
    t.jsonb "config", default: {}, null: false
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["special_date_id", "active", "position"], name: "index_sd_questions_on_sd_id_active_position"
    t.index ["special_date_id", "slug"], name: "index_special_date_questions_on_special_date_id_and_slug", unique: true
    t.index ["special_date_id"], name: "index_special_date_questions_on_special_date_id"
  end

  create_table "special_dates", force: :cascade do |t|
    t.string "slug", null: false
    t.jsonb "title", default: {}, null: false
    t.jsonb "description", default: {}, null: false
    t.jsonb "letter_placeholder", default: {}, null: false
    t.string "category", null: false
    t.text "icon_svg", null: false
    t.integer "default_month"
    t.integer "default_day"
    t.string "country_code", limit: 2
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active", "position"], name: "index_special_dates_on_active_and_position"
    t.index ["category"], name: "index_special_dates_on_category"
    t.index ["country_code"], name: "index_special_dates_on_country_code"
    t.index ["default_month", "default_day"], name: "index_special_dates_on_default_month_and_default_day"
    t.index ["slug"], name: "index_special_dates_on_slug", unique: true
    t.check_constraint "default_month IS NULL AND default_day IS NULL OR default_month >= 1 AND default_month <= 12 AND default_day >= 1 AND default_day <= 31", name: "special_dates_valid_default_month_day"
  end

  create_table "stamp_categories", force: :cascade do |t|
    t.string "slug", null: false
    t.jsonb "name", default: {}, null: false
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["position"], name: "index_stamp_categories_on_position"
    t.index ["slug"], name: "index_stamp_categories_on_slug", unique: true
  end

  create_table "stamps", force: :cascade do |t|
    t.bigint "stamp_category_id", null: false
    t.string "slug", null: false
    t.jsonb "name", default: {}, null: false
    t.text "svg_content", null: false
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active", "position"], name: "index_stamps_on_active_and_position"
    t.index ["slug"], name: "index_stamps_on_slug", unique: true
    t.index ["stamp_category_id", "position"], name: "index_stamps_on_stamp_category_id_and_position"
    t.index ["stamp_category_id"], name: "index_stamps_on_stamp_category_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest"
    t.datetime "email_verified_at"
    t.string "reset_token_digest"
    t.datetime "reset_sent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_token_digest"], name: "index_users_on_reset_token_digest", unique: true
  end

  add_foreign_key "emotional_snapshots", "letters"
  add_foreign_key "identities", "users"
  add_foreign_key "letter_question_answers", "letters", on_delete: :cascade
  add_foreign_key "letter_question_answers", "special_date_questions", on_delete: :nullify
  add_foreign_key "letters", "special_dates", on_delete: :nullify
  add_foreign_key "letters", "stamps", on_delete: :restrict
  add_foreign_key "oauth_states", "users"
  add_foreign_key "predictions", "letters"
  add_foreign_key "special_date_email_templates", "special_dates", on_delete: :cascade
  add_foreign_key "special_date_questions", "special_dates", on_delete: :cascade
  add_foreign_key "stamps", "stamp_categories"
end
