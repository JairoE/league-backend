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
    Rails.logger.info("UsersController#sign_up riot_id=#{riot_id}")
    account_info = riot_client.fetch_account_by_riot_id(parsed_riot_id.game_name, parsed_riot_id.tag_line)
    summoner_info = riot_client.fetch_summoner_by_puuid(account_info["puuid"])
    @user = User.find_or_create_by(
      summonerName: riot_id,
      accountId: summoner_info["accountId"],
      profileIconId: summoner_info["profileIconId"],
      summonerLevel: summoner_info["summonerLevel"],
      email: user_params["email"],
      summonerId: summoner_info["id"]
    )

    render json: @user

  end

  def sign_in

    riot_id = params[:summonerName]
    parsed_riot_id = RiotIdParser.parse(riot_id)
    Rails.logger.info("UsersController#sign_in riot_id=#{riot_id}")
    account_info = riot_client.fetch_account_by_riot_id(parsed_riot_id.game_name, parsed_riot_id.tag_line)
    summoner_info = riot_client.fetch_summoner_by_puuid(account_info["puuid"])
    @user = User.find_by(summonerName: riot_id, email: params[:email])
    Rails.logger.info("UsersController#sign_in summoner_id=#{summoner_info['id']}")

    render json: @user

  end

  def fetch_user

    riot_id = params[:summonerName]
    parsed_riot_id = RiotIdParser.parse(riot_id)
    Rails.logger.info("UsersController#fetch_user riot_id=#{riot_id}")
    account_info = riot_client.fetch_account_by_riot_id(parsed_riot_id.game_name, parsed_riot_id.tag_line)
    summoner_info = riot_client.fetch_summoner_by_puuid(account_info["puuid"])
    @user = User.find_or_create_by(
      summonerName: riot_id,
      accountId: summoner_info["accountId"],
      profileIconId: summoner_info["profileIconId"],
      summonerLevel: summoner_info["summonerLevel"],
      summonerId: summoner_info["id"]
    )

    render json: @user

  end

  def fetch_rank
    user = User.find(params[:id])
    Rails.logger.info("UsersController#fetch_rank summoner_id=#{user['summonerId']}")
    summonerInfo = riot_client.fetch_rank_by_summoner_id(user["summonerId"])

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
