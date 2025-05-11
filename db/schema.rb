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

ActiveRecord::Schema[8.0].define(version: 2025_05_11_112418) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "contributions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "tontine_id", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.integer "cycle_number", null: false
    t.integer "status", default: 0
    t.datetime "confirmed_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tontine_id"], name: "index_contributions_on_tontine_id"
    t.index ["user_id", "tontine_id", "cycle_number"], name: "index_contributions_on_user_id_and_tontine_id_and_cycle_number", unique: true
    t.index ["user_id"], name: "index_contributions_on_user_id"
  end

  create_table "distribution_schedules", force: :cascade do |t|
    t.bigint "tontine_id", null: false
    t.bigint "beneficiary_id", null: false
    t.integer "cycle_number", null: false
    t.date "scheduled_date", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.integer "status", default: 0
    t.datetime "distributed_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["beneficiary_id"], name: "index_distribution_schedules_on_beneficiary_id"
    t.index ["tontine_id", "cycle_number"], name: "index_distribution_schedules_on_tontine_id_and_cycle_number", unique: true
    t.index ["tontine_id"], name: "index_distribution_schedules_on_tontine_id"
  end

  create_table "installs", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_installs_on_email", unique: true
    t.index ["reset_password_token"], name: "index_installs_on_reset_password_token", unique: true
  end

  create_table "invitations", force: :cascade do |t|
    t.bigint "tontine_id", null: false
    t.bigint "sender_id", null: false
    t.string "email", null: false
    t.string "token", null: false
    t.integer "status", default: 0
    t.datetime "accepted_at", precision: nil
    t.datetime "expires_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["sender_id"], name: "index_invitations_on_sender_id"
    t.index ["token"], name: "index_invitations_on_token", unique: true
    t.index ["tontine_id"], name: "index_invitations_on_tontine_id"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "contribution_id"
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.integer "payment_method", null: false
    t.string "transaction_id"
    t.integer "status", default: 0
    t.string "error_message"
    t.datetime "completed_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contribution_id"], name: "index_payments_on_contribution_id"
    t.index ["transaction_id"], name: "index_payments_on_transaction_id", unique: true
    t.index ["user_id"], name: "index_payments_on_user_id"
  end

  create_table "tontine_memberships", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "tontine_id", null: false
    t.boolean "received_fund", default: false
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tontine_id"], name: "index_tontine_memberships_on_tontine_id"
    t.index ["user_id", "tontine_id"], name: "index_tontine_memberships_on_user_id_and_tontine_id", unique: true
    t.index ["user_id"], name: "index_tontine_memberships_on_user_id"
  end

  create_table "tontines", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.decimal "contribution_amount", precision: 10, scale: 2, null: false
    t.string "frequency", null: false
    t.date "start_date", null: false
    t.date "end_date", null: false
    t.integer "status", default: 0
    t.bigint "owner_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_id"], name: "index_tontines_on_owner_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "full_name", null: false
    t.string "phone_number", null: false
    t.string "avatar_url"
    t.boolean "admin", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "encrypted_password"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["encrypted_password"], name: "index_users_on_encrypted_password"
  end

  add_foreign_key "contributions", "tontines"
  add_foreign_key "contributions", "users"
  add_foreign_key "distribution_schedules", "tontines"
  add_foreign_key "distribution_schedules", "users", column: "beneficiary_id"
  add_foreign_key "invitations", "tontines"
  add_foreign_key "invitations", "users", column: "sender_id"
  add_foreign_key "payments", "contributions"
  add_foreign_key "payments", "users"
  add_foreign_key "tontine_memberships", "tontines"
  add_foreign_key "tontine_memberships", "users"
  add_foreign_key "tontines", "users", column: "owner_id"
end
