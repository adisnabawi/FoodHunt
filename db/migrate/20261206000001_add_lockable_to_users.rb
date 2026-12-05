class AddLockableToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :failed_attempts, :integer, default: 0, null: false
    add_column :users, :locked_at, :datetime
    add_index :users, "lower(username)", unique: true, name: "index_users_on_lower_username"
  end
end
