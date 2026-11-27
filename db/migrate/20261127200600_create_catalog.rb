class CreateCatalog < ActiveRecord::Migration[8.1]
  def change
    create_table :makes do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :country
      t.timestamps
    end
    add_index :makes, :name, unique: true
    add_index :makes, :slug, unique: true

    create_table :car_models do |t|
      t.references :make, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.timestamps
    end
    add_index :car_models, [ :make_id, :slug ], unique: true
  end
end
