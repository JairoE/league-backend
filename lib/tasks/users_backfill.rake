namespace :users do
  desc "Backfill riot_id and puuid for existing users"
  task backfill_riot_id_puuid: :environment do
    Rails.logger.info("users:backfill_riot_id_puuid start")
    UserBackfillService.new.backfill!
    Rails.logger.info("users:backfill_riot_id_puuid done")
  end
end
