class GamesController < ApplicationController
  before_action :set_game, only: [:show, :hit, :stand, :restart]

  def new
    @game = Game.new
  end

  def create
    # Start a new engine and persist its initial state.
    engine = Blackjack::GameEngine.start_new_game
    data   = engine.to_h

    @game = Game.create!(
      state:       data["state"],
      deck:        data["deck"],
      player_hand: data["player_hand"],
      dealer_hand: data["dealer_hand"],
      result:      data["result_message"]
    )

    redirect_to @game
  end

  def show
    # Build engine for rendering current state.
    @engine = @game.engine
  end

  def hit
    engine = @game.engine
    engine.hit_player
    @game.update_from_engine!(engine)

    redirect_to @game
  end

  def stand
    engine = @game.engine
    engine.stand
    @game.update_from_engine!(engine)

    redirect_to @game
  end

  def restart
    # Replace current game state with a new engine.
    engine = Blackjack::GameEngine.start_new_game
    @game.update_from_engine!(engine)

    redirect_to @game
  end

  private

  def set_game
    # Fetch the game record for member actions.
    @game = Game.find(params[:id])
  end
end
