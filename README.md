This is the Ruby on Rails back-end for this repo:

https://github.com/JairoE/league-frontend

## Requirements

- Ruby 2.6
- Bundler
- Postgres running locally
- `RIOT_API_KEY` set (optional, but required for Riot API calls)

## Install

1. `cd league-backend`
2. `bundle install`
3. `bin/rails db:create db:migrate`

## Run

- Apple Silicon: `arch -x86_64 bin/rails s -p 3001`
- Intel: `bin/rails s -p 3001`

Server will be on `http://localhost:3001`.

kill existing servers:

- `lsof -wni tcp:3001`
- `kill -9 <PID>`

reset db:

- arch -x86_64 bundle exec rails db:reset
