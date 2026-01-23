class UserSerializer < ActiveModel::Serializer
  attributes :id, :summonerName, :riot_id, :puuid, :profileIconId, :summonerLevel, :email
end
