class UpdateUsersForRiotIdPuuid < ActiveRecord::Migration[5.1]
  def change
    add_column :users, :puuid, :string
    add_column :users, :riot_id, :string

    add_index :users, :puuid
    add_index :users, :riot_id

    remove_column :users, :accountId, :integer
    remove_column :users, :summonerId, :integer
  end
end
