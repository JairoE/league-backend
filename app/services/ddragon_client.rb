class DdragonClient
  VERSIONS_URL = "https://ddragon.leagueoflegends.com/api/versions.json"
  DATA_BASE_URL = "https://ddragon.leagueoflegends.com/cdn"
  LOCALE = "en_US"

  def latest_version
    return @latest_version if @latest_version

    Rails.logger.info("DdragonClient#latest_version url=#{VERSIONS_URL}")
    versions = JSON.parse(RestClient.get(VERSIONS_URL))
    @latest_version = versions.first
    Rails.logger.info("DdragonClient#latest_version latest=#{@latest_version}")
    @latest_version
  end

  def champion_data
    version = latest_version
    url = "#{DATA_BASE_URL}/#{version}/data/#{LOCALE}/champion.json"
    Rails.logger.info("DdragonClient#champion_data url=#{url}")
    JSON.parse(RestClient.get(url))["data"]
  end

  def image_url_for(champ_name)
    version = latest_version
    image_name = champ_name.gsub(/[ '.]/, "")
    "#{DATA_BASE_URL}/#{version}/img/champion/#{image_name}.png"
  end
end
