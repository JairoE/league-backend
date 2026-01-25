class ChampionsController < ApplicationController

  before_action :ensure_champions_loaded, only: [:index, :show]

  def index
    @champs = Champion.all

    render json: @champs
  end

  def show
    Rails.logger.info("ChampionsController#show lookup champ_id=#{params[:id]}")
    @champ = Champion.find_by(champ_id: params[:id])

    render json: @champ
  end

  private

  def ensure_champions_loaded
    return if Champion.exists?

    client = DdragonClient.new
    Rails.logger.info("ChampionsController#ensure_champions_loaded fetch_champions=true")
    champs = client.champion_data
    Rails.logger.info("ChampionsController#ensure_champions_loaded champions_count=#{champs.size}")
    champs.each do |champ|
      champ = champ[1]
      image = client.image_url_for(champ["name"])
      champ_key = champ["key"]
      Rails.logger.info("ChampionsController#ensure_champions_loaded create_champion key=#{champ_key} name=#{champ["name"]}")
      Champion.create(champ_id: champ_key, name: champ["name"], nickname: champ["title"], image_url: image)
    end
  end

end
