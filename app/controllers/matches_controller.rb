class MatchesController < ApplicationController
  rescue_from RiotApiClient::RequestError, with: :render_riot_error
  rescue_from ArgumentError, with: :render_bad_request

  def index
    @user = User.find(params[:user_id])
    riot_id = @user.riot_id.presence || @user.summonerName
    parsed_riot_id = RiotIdParser.parse(riot_id)
    Rails.logger.info("MatchesController#index riot_id=#{riot_id} user_id=#{@user.id}")
    account_info = riot_client.fetch_account_by_riot_id(parsed_riot_id.game_name, parsed_riot_id.tag_line)
    match_list = riot_client.fetch_match_ids_by_puuid(account_info["puuid"], start: 0, count: 20)

    @matches = createMatches(match_list, @user)

    render json: @matches
  end

  def createMatches(matchList, user)
    matchList.map do |match|
      game_id = match.is_a?(Hash) ? match["gameId"].to_s : match.to_s
      match = Match.find_or_create_by(game_id: game_id)
      UserMatch.find_or_create_by(match_id: match.id, user_id: user.id)
      match
    end
  end

  def show
    game= Match.find(params[:id])

    if(game[:game_info] == nil)
      match_id = game["game_id"].to_s
      match_id = "NA1_#{match_id}" unless match_id.include?("_")
      Rails.logger.info("MatchesController#show match_id=#{match_id}")
      game_info = riot_client.fetch_match_by_id(match_id)
      stringRep = game_info.to_s
      game.update(game_info: stringRep)
    end

    stringRep = game[:game_info]

    render json: eval(stringRep)

  end

  private

  def riot_client
    @riot_client ||= RiotApiClient.new
  end

  def render_riot_error(exception)
    status = exception.respond_to?(:status) ? exception.status : :bad_gateway
    detail = exception.respond_to?(:body) ? exception.body : exception.message
    Rails.logger.error("MatchesController#render_riot_error status=#{status} detail=#{detail}")
    render json: { status: status, error: "riot_api_error", detail: detail }, status: status
  end

  def render_bad_request(exception)
    Rails.logger.error("MatchesController#render_bad_request detail=#{exception.message}")
    render json: { status: 400, error: "invalid_riot_id", detail: exception.message }, status: :bad_request
  end
end
