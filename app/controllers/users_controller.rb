class UsersController < ApplicationController
  rescue_from RiotApiClient::RequestError, with: :render_riot_error
  rescue_from ArgumentError, with: :render_bad_request

  def index
    @users = User.all
    render json: @users
  end

  def sign_up

    riot_id = params[:summonerName]
    parsed_riot_id = RiotIdParser.parse(riot_id)
    canonical_riot_id = "#{parsed_riot_id.game_name}##{parsed_riot_id.tag_line}"
    Rails.logger.info("UsersController#sign_up riot_id=#{riot_id}")
    account_info = riot_client.fetch_account_by_riot_id(parsed_riot_id.game_name, parsed_riot_id.tag_line)
    summoner_info = riot_client.fetch_summoner_by_puuid(account_info["puuid"])
    @user = UserRiotUpsertService.new.upsert!(
      riot_id: canonical_riot_id,
      puuid: account_info["puuid"],
      summoner_info: summoner_info,
      email: user_params["email"]
    )

    render json: @user

  end

  def sign_in

    riot_id = params[:summonerName]
    parsed_riot_id = RiotIdParser.parse(riot_id)
    canonical_riot_id = "#{parsed_riot_id.game_name}##{parsed_riot_id.tag_line}"
    Rails.logger.info("UsersController#sign_in riot_id=#{riot_id}")
    account_info = riot_client.fetch_account_by_riot_id(parsed_riot_id.game_name, parsed_riot_id.tag_line)
    summoner_info = riot_client.fetch_summoner_by_puuid(account_info["puuid"])
    existing_user = User.find_by(riot_id: canonical_riot_id, email: params[:email])
    @user = if existing_user
      UserRiotUpsertService.new.upsert!(
        riot_id: canonical_riot_id,
        puuid: account_info["puuid"],
        summoner_info: summoner_info,
        email: existing_user.email
      )
    else
      Rails.logger.info("UsersController#sign_in user_not_found riot_id=#{canonical_riot_id} email=#{params[:email]}")
      nil
    end
    Rails.logger.info("UsersController#sign_in summoner_id=#{summoner_info['id']} puuid=#{account_info['puuid']}")

    render json: @user

  end

  def fetch_user

    riot_id = params[:summonerName]
    # the parser adds a default tag line if one is not provided
    parsed_riot_id = RiotIdParser.parse(riot_id)
    # the final canonical riot id is the game name and tag line combined
    canonical_riot_id = "#{parsed_riot_id.game_name}##{parsed_riot_id.tag_line}"
    Rails.logger.info("UsersController#fetch_user riot_id=#{riot_id}")
    account_info = riot_client.fetch_account_by_riot_id(parsed_riot_id.game_name, parsed_riot_id.tag_line)
    summoner_info = riot_client.fetch_summoner_by_puuid(account_info["puuid"])
    @user = UserRiotUpsertService.new.upsert!(
      riot_id: canonical_riot_id,
      puuid: account_info["puuid"],
      summoner_info: summoner_info
    )

    render json: @user

  end

  def fetch_rank
    user = User.find(params[:id])
    Rails.logger.info("UsersController#fetch_rank user_id=#{user.id} puuid=#{user.puuid}")
    summoner_info = riot_client.fetch_summoner_by_puuid(user.puuid)
    summonerInfo = riot_client.fetch_rank_by_summoner_id(summoner_info["id"])

    render json: summonerInfo


  end

  def edit

  end

  def show
    @user = User.find(params[:id])

    render json: @user
  end

  def update

  end

  def destroy

  end

  private

  def user_params
    params.require(:user).permit(:summonerName, :email)
  end

  def riot_client
    @riot_client ||= RiotApiClient.new
  end

  def render_riot_error(exception)
    status = exception.respond_to?(:status) ? exception.status : :bad_gateway
    detail = exception.respond_to?(:body) ? exception.body : exception.message
    Rails.logger.error("UsersController#render_riot_error status=#{status} detail=#{detail}")
    render json: { status: status, error: "riot_api_error", detail: detail }, status: status
  end

  def render_bad_request(exception)
    Rails.logger.error("UsersController#render_bad_request detail=#{exception.message}")
    render json: { status: 400, error: "invalid_riot_id", detail: exception.message }, status: :bad_request
  end
end
