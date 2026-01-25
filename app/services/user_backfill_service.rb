class UserBackfillService
  def initialize(riot_client: RiotApiClient.new, logger: Rails.logger)
    @riot_client = riot_client
    @logger = logger
  end

  def backfill!
    logger.info("UserBackfillService.backfill start")

    users_to_update.find_each do |user|
      backfill_user(user)
    end

    logger.info("UserBackfillService.backfill done")
  end

  private

  attr_reader :riot_client, :logger

  def users_to_update
    User.where(riot_id: [nil, ""]).or(User.where(puuid: [nil, ""]))
  end

  def backfill_user(user)
    riot_id = user.riot_id.presence || user.summonerName
    if riot_id.blank?
      logger.warn("UserBackfillService.backfill skip_user_missing_riot_id user_id=#{user.id}")
      return
    end

    parsed_riot_id = RiotIdParser.parse(riot_id)
    account_info = riot_client.fetch_account_by_riot_id(parsed_riot_id.game_name, parsed_riot_id.tag_line)
    summoner_info = riot_client.fetch_summoner_by_puuid(account_info["puuid"])

    update_attrs = {
      riot_id: "#{parsed_riot_id.game_name}##{parsed_riot_id.tag_line}",
      puuid: account_info["puuid"],
      profileIconId: summoner_info["profileIconId"],
      summonerLevel: summoner_info["summonerLevel"]
    }

    user.update!(update_attrs)
    logger.info("UserBackfillService.backfill updated_user user_id=#{user.id} riot_id=#{update_attrs[:riot_id]}")
  rescue ArgumentError => e
    logger.error("UserBackfillService.backfill invalid_riot_id user_id=#{user.id} detail=#{e.message}")
  rescue RiotApiClient::RequestError => e
    status = e.respond_to?(:status) ? e.status : "unknown"
    logger.error("UserBackfillService.backfill riot_error user_id=#{user.id} status=#{status}")
  rescue StandardError => e
    logger.error("UserBackfillService.backfill failed user_id=#{user.id} error=#{e.class} detail=#{e.message}")
  end
end
