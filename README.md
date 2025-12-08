# Blackjack Praeses

Single-player Blackjack versus the dealer, built with Rails 8.1.1 and a plain Ruby game engine (deck, hand, card, and engine services under `app/services/blackjack`).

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

## Gameplay
- Start a new game from the home page.
- Actions: Hit, Stand; Reset returns to the start page; Play Again restarts after a completed hand.
- Dealer draws to 17; aces count as 1 or 11. Result and state are shown with alerts.

## Tests
No automated tests are defined yet. Run future suites with:
```bash
bin/rails test
```
