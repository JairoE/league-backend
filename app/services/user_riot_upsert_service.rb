class UserRiotUpsertService
  def initialize(logger: Rails.logger)
    @logger = logger
  end

  def upsert!(riot_id:, puuid:, summoner_info:, email: nil)
    logger.info("UserRiotUpsertService.upsert start riot_id=#{riot_id} puuid=#{puuid}")
    user = find_user(puuid, riot_id)

    update_attrs = {
      riot_id: riot_id,
      summonerName: riot_id,
      profileIconId: summoner_info["profileIconId"],
      summonerLevel: summoner_info["summonerLevel"],
      puuid: puuid
    }
    update_attrs[:email] = email if email.present?
    Rails.logger.info("UserRiotUpsertService.upsert update_attrs=#{update_attrs}")
    user.assign_attributes(update_attrs)
    save_user(user)
  rescue StandardError => e
    logger.error("UserRiotUpsertService.upsert failed riot_id=#{riot_id} puuid=#{puuid} error=#{e.class} detail=#{e.message}")
    raise
  end

  private

  attr_reader :logger

  def find_user(puuid, riot_id)
    User.find_by(puuid: puuid) || User.find_by(riot_id: riot_id) || User.new
  end

  def save_user(user)
    if user.changed?
      user.save!
      logger.info("UserRiotUpsertService.upsert saved user_id=#{user.id} riot_id=#{user.riot_id}")
    else
      logger.info("UserRiotUpsertService.upsert no_changes user_id=#{user.id} riot_id=#{user.riot_id}")
    end

    user
  end
end
