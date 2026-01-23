class ChampionsController < ApplicationController


  URL = "https://ddragon.leagueoflegends.com/cdn/13.24.1/data/en_US/champion.json"
  API_KEY = "RGAPI-00e7bd91-9e43-429a-b148-b8f632e34339"
  IMAGEURL = "https://ddragon.leagueoflegends.com/cdn/13.24.1/img/champion/"
  def index
    @champs = Champion.all

    if(@champs.size == 0)
      url = URL
      Rails.logger.info("ChampionsController#index champions_url=#{url}")
      champs = JSON.parse(RestClient.get(url))["data"]
      champs.each do |champ|
        champ = champ[1]
        name = champ["name"].gsub(/[ '.]/, "")
        image = IMAGEURL + name + ".png"
        Champion.create(champ_id: champ["id"], name: champ["name"], nickname: champ["title"], image_url: image)
      end
      @champs = Champion.all
    end

    render json: @champs
  end

  def show
    @champ = Champion.find_by(champ_id: params[:id])

    render json: @champ
  end

end
