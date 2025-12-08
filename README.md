# Blackjack Praeses

Single-player Blackjack versus the dealer, built with Rails 8.1.1 and a Ruby game engine (deck, hand, card, and engine services under `app/services/blackjack`). Features betting, double down, pair splitting, and persistence of game state.

## Prerequisites
- Ruby 3.2.2 (see `.ruby-version`, rbenv recommended)
- Bundler 4.x
- SQLite (used for development/test)

## Setup
```bash
bundle install
bin/rails db:prepare
```

## Run the app
```bash
bin/rails server
```
Then open http://localhost:3000 and start a game.

## Docker
Build and run:
```bash
docker build -t blackjack_praeses .
docker run --rm -p 3000:3000 blackjack_praeses
```
The container will auto-run `db:prepare` on start.

## Gameplay
- Start a new game from the home page.
- Actions: Hit, Stand, Double Down, Split (on matching ranks); Reset returns to the start page; Play Again restarts after a completed hand.
- Dealer draws to 17 (stands on all 17s); aces count as 1 or 11.
- Bets/Balance tracked per game; invalid bets (> balance) are rejected on start.
- Per-hand outcomes shown with status pills; win/lose sounds; out-of-funds modal prompts reset.

## Tests
Run the test suite:
```bash
bin/rails test
```
