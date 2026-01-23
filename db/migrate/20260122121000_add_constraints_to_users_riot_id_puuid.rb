class AddConstraintsToUsersRiotIdPuuid < ActiveRecord::Migration[5.1]
  def change
    change_column_null :users, :riot_id, false
    change_column_null :users, :puuid, false

    remove_index :users, :riot_id if index_exists?(:users, :riot_id)
    remove_index :users, :puuid if index_exists?(:users, :puuid)

    add_index :users, :riot_id, unique: true
    add_index :users, :puuid, unique: true
  end
end
