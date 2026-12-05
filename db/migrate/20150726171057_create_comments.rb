class CreateComments < ActiveRecord::Migration[4.2]
  def change
    create_table :comments do |t|
      t.string :user_name
      t.text :body
      t.integer :recipe_id

      t.timestamps
    end
  end
end
