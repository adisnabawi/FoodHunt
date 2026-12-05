class CreateVisits < ActiveRecord::Migration[8.1]
  def change
    create_table :visits do |t|
      t.references :user, null: false, foreign_key: true
      t.references :recipe, null: false, foreign_key: true
      t.integer :points, null: false, default: 0
      t.boolean :verified, null: false, default: false
      t.boolean :trailblazer, null: false, default: false
      t.date :visited_on, null: false
      t.timestamps
    end
    add_index :visits, [ :user_id, :recipe_id, :visited_on ], unique: true
    add_index :visits, :created_at

    add_column :recipes, :latitude, :decimal, precision: 9, scale: 6
    add_column :recipes, :longitude, :decimal, precision: 9, scale: 6
  end
end
