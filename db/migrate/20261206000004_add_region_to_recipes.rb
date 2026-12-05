class AddRegionToRecipes < ActiveRecord::Migration[8.1]
  def change
    add_column :recipes, :state, :string
    add_column :recipes, :district, :string
    add_index :recipes, [ :state, :district ]
  end
end
