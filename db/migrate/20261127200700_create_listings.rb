class CreateListings < ActiveRecord::Migration[8.1]
  def change
    create_table :listings do |t|
      t.references :user, null: false, foreign_key: true
      t.references :car_model, null: false, foreign_key: true
      t.string :title, null: false
      t.string :slug, null: false
      t.integer :year, null: false
      t.bigint :price, null: false # VND, no minor unit
      t.integer :mileage_km, null: false, default: 0
      t.integer :fuel_type, null: false, default: 0
      t.integer :transmission, null: false, default: 0
      t.integer :body_type, null: false, default: 0
      t.string :color
      t.text :description
      t.string :address
      t.string :city, null: false
      t.decimal :latitude, precision: 10, scale: 6
      t.decimal :longitude, precision: 10, scale: 6
      t.integer :status, null: false, default: 0
      t.datetime :published_at
      t.datetime :featured_until
      t.integer :views_count, null: false, default: 0
      t.integer :favorites_count, null: false, default: 0
      t.timestamps
    end
    add_index :listings, [ :status, :published_at ]
    add_index :listings, :price
    add_index :listings, :year
    add_index :listings, :city
    add_index :listings, :featured_until
    add_index :listings, [ :latitude, :longitude ]

    create_table :listing_photos do |t|
      t.references :listing, null: false, foreign_key: true
      t.string :image, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end

    create_table :favorites do |t|
      t.references :user, null: false, foreign_key: true
      t.references :listing, null: false, foreign_key: true
      t.timestamps
    end
    add_index :favorites, [ :user_id, :listing_id ], unique: true

    create_table :price_changes do |t|
      t.references :listing, null: false, foreign_key: true
      t.bigint :old_price, null: false
      t.bigint :new_price, null: false
      t.datetime :created_at, null: false
    end

    create_table :inquiries do |t|
      t.references :listing, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.string :name, null: false
      t.string :email, null: false
      t.string :phone
      t.text :message, null: false
      t.datetime :read_at
      t.timestamps
    end

    create_table :payments do |t|
      t.references :user, null: false, foreign_key: true
      t.references :listing, null: false, foreign_key: true
      t.string :stripe_session_id
      t.bigint :amount, null: false
      t.string :currency, null: false, default: "vnd"
      t.integer :status, null: false, default: 0
      t.datetime :paid_at
      t.timestamps
    end
    add_index :payments, :stripe_session_id, unique: true
  end
end
