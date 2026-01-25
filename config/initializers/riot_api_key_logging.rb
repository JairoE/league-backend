if ENV["RIOT_API_KEY"].to_s.strip.empty?
  Rails.logger.warn("RIOT_API_KEY is missing; Riot API calls will fail.")
else
  Rails.logger.info("RIOT_API_KEY is configured.")
end
