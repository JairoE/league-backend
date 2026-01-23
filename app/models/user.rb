class User < ApplicationRecord
  validates :summonerName, presence: true
  validates :riot_id, presence: true, format: { with: /\A[^#]+\#[^#]+\z/ }
  validates :puuid, presence: true

  has_many :user_matches

end
