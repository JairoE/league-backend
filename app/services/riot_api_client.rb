require "cgi"

class RiotApiClient
  ACCOUNT_BY_RIOT_ID_URL = "https://americas.api.riotgames.com/riot/account/v1/accounts/by-riot-id/"
  SUMMONER_BY_PUUID_URL = "https://na1.api.riotgames.com/lol/summoner/v4/summoners/by-puuid/"
  RANK_BY_SUMMONER_URL = "https://na1.api.riotgames.com/lol/league/v4/entries/by-summoner/"
  MATCH_IDS_BY_PUUID_URL = "https://americas.api.riotgames.com/lol/match/v5/matches/by-puuid/"
  MATCH_DETAIL_URL = "https://americas.api.riotgames.com/lol/match/v5/matches/"

  RequestError = Class.new(StandardError)

  def initialize(api_key: ENV["RIOT_API_KEY"] || "RGAPI-00e7bd91-9e43-429a-b148-b8f632e34339")
    @api_key = api_key
  end

  def fetch_account_by_riot_id(game_name, tag_line)
    url = ACCOUNT_BY_RIOT_ID_URL + "#{CGI.escape(game_name.to_s)}/#{CGI.escape(tag_line.to_s)}"
    Rails.logger.info("RiotApiClient.fetch_account_by_riot_id url=#{url}")
    get_json(url)
  end

  def fetch_summoner_by_puuid(puuid)
    url = SUMMONER_BY_PUUID_URL + CGI.escape(puuid.to_s)
    Rails.logger.info("RiotApiClient.fetch_summoner_by_puuid url=#{url}")
    get_json(url)
  end

  def fetch_rank_by_summoner_id(summoner_id)
    url = RANK_BY_SUMMONER_URL + CGI.escape(summoner_id.to_s)
    Rails.logger.info("RiotApiClient.fetch_rank_by_summoner_id url=#{url}")
    get_json(url)
  end

  def fetch_match_ids_by_puuid(puuid, start: 0, count: 20)
    base_url = MATCH_IDS_BY_PUUID_URL + CGI.escape(puuid.to_s) + "/ids"
    Rails.logger.info("RiotApiClient.fetch_match_ids_by_puuid url=#{base_url} start=#{start} count=#{count}")
    get_json(base_url, query: { start: start, count: count })
  end

  def fetch_match_by_id(match_id)
    url = MATCH_DETAIL_URL + CGI.escape(match_id.to_s)
    Rails.logger.info("RiotApiClient.fetch_match_by_id url=#{url}")
    get_json(url)
  end

  private

  attr_reader :api_key

  def get_json(url, query: nil)
    unless api_key.present?
      Rails.logger.error("RiotApiClient missing_api_key url=#{url}")
      raise RequestError, "missing_riot_api_key"
    end
    request_url = build_url(url, query)
    Rails.logger.info("RiotApiClient.request_start url=#{request_url}")
    response = RestClient.get(request_url, { "X-Riot-Token" => api_key })
    Rails.logger.info("RiotApiClient.request_ok url=#{url} status=#{response.code}")
    JSON.parse(response)
  rescue RestClient::ExceptionWithResponse => e
    status = e.http_code
    body = e.response&.body
    Rails.logger.error("RiotApiClient.request_failed url=#{url} status=#{status} body=#{body}")
    error = RequestError.new("riot_api_failed")
    error.define_singleton_method(:status) { status }
    error.define_singleton_method(:body) { body }
    raise error
  end

  def build_url(url, query)
    return url if query.blank?

    query_string = query.compact.map { |key, value| "#{CGI.escape(key.to_s)}=#{CGI.escape(value.to_s)}" }.join("&")
    "#{url}?#{query_string}"
  end
end
