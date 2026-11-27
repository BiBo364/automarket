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

ActiveRecord::Schema[8.1].define(version: 2026_11_27_200700) do
  create_table "car_models", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "make_id", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["make_id", "slug"], name: "index_car_models_on_make_id_and_slug", unique: true
    t.index ["make_id"], name: "index_car_models_on_make_id"
  end

  create_table "favorites", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "listing_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["listing_id"], name: "index_favorites_on_listing_id"
    t.index ["user_id", "listing_id"], name: "index_favorites_on_user_id_and_listing_id", unique: true
    t.index ["user_id"], name: "index_favorites_on_user_id"
  end

  create_table "inquiries", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "listing_id", null: false
    t.bigint "user_id"
    t.string "name", null: false
    t.string "email", null: false
    t.string "phone"
    t.text "message", null: false
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["listing_id"], name: "index_inquiries_on_listing_id"
    t.index ["user_id"], name: "index_inquiries_on_user_id"
  end

  create_table "listing_photos", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "listing_id", null: false
    t.string "image", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["listing_id"], name: "index_listing_photos_on_listing_id"
  end

  create_table "listings", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "car_model_id", null: false
    t.string "title", null: false
    t.string "slug", null: false
    t.integer "year", null: false
    t.bigint "price", null: false
    t.integer "mileage_km", default: 0, null: false
    t.integer "fuel_type", default: 0, null: false
    t.integer "transmission", default: 0, null: false
    t.integer "body_type", default: 0, null: false
    t.string "color"
    t.text "description"
    t.string "address"
    t.string "city", null: false
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.integer "status", default: 0, null: false
    t.datetime "published_at"
    t.datetime "featured_until"
    t.integer "views_count", default: 0, null: false
    t.integer "favorites_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["car_model_id"], name: "index_listings_on_car_model_id"
    t.index ["city"], name: "index_listings_on_city"
    t.index ["featured_until"], name: "index_listings_on_featured_until"
    t.index ["latitude", "longitude"], name: "index_listings_on_latitude_and_longitude"
    t.index ["price"], name: "index_listings_on_price"
    t.index ["status", "published_at"], name: "index_listings_on_status_and_published_at"
    t.index ["user_id"], name: "index_listings_on_user_id"
    t.index ["year"], name: "index_listings_on_year"
  end

  create_table "makes", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "country"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_makes_on_name", unique: true
    t.index ["slug"], name: "index_makes_on_slug", unique: true
  end

  create_table "payments", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "listing_id", null: false
    t.string "stripe_session_id"
    t.bigint "amount", null: false
    t.string "currency", default: "vnd", null: false
    t.integer "status", default: 0, null: false
    t.datetime "paid_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["listing_id"], name: "index_payments_on_listing_id"
    t.index ["stripe_session_id"], name: "index_payments_on_stripe_session_id", unique: true
    t.index ["user_id"], name: "index_payments_on_user_id"
  end

  create_table "price_changes", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "listing_id", null: false
    t.bigint "old_price", null: false
    t.bigint "new_price", null: false
    t.datetime "created_at", null: false
    t.index ["listing_id"], name: "index_price_changes_on_listing_id"
  end

  create_table "users", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "name", null: false
    t.string "phone"
    t.integer "role", default: 0, null: false
    t.string "dealership_name"
    t.string "city"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "car_models", "makes"
  add_foreign_key "favorites", "listings"
  add_foreign_key "favorites", "users"
  add_foreign_key "inquiries", "listings"
  add_foreign_key "inquiries", "users"
  add_foreign_key "listing_photos", "listings"
  add_foreign_key "listings", "car_models"
  add_foreign_key "listings", "users"
  add_foreign_key "payments", "listings"
  add_foreign_key "payments", "users"
  add_foreign_key "price_changes", "listings"
end
