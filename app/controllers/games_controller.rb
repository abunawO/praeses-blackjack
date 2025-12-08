class GamesController < ApplicationController
  before_action :set_game, only: [ :show, :hit, :stand, :restart, :double_down, :split ]

  def new
    @game = Game.new
  end

  def create
    # Start a new engine and persist its initial state.
    engine = Blackjack::GameEngine.start_new_game
    data   = engine.to_h
    bet_amount = params.dig(:game, :bet_amount).presence&.to_i || 100
    player_balance = params.dig(:game, :player_balance).presence&.to_i || 1000

    if bet_amount <= 0 || player_balance <= 0 || bet_amount > player_balance
      redirect_to new_game_path, alert: "Bet must be positive and cannot exceed your balance." and return
    end

    @game = Game.create!(
      state:       data["state"],
      deck:        data["deck"],
      player_hand: {
        "hands" => data["player_hands"],
        "current_hand_index" => data["current_hand_index"],
        "hand_results" => data["hand_results"],
        "doubled_down" => data["doubled_down"]
      },
      dealer_hand: data["dealer_hand"],
      result:      data["result_message"],
      bet_amount: bet_amount,
      player_balance: player_balance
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
    @game.settle!(engine) if engine.terminal_state?

    redirect_to @game
  end

  def stand
    engine = @game.engine
    engine.stand
    @game.update_from_engine!(engine)
    @game.settle!(engine) if engine.terminal_state?

    redirect_to @game
  end

  def double_down
    engine = @game.engine
    engine.double_down
    @game.update_from_engine!(engine)
    @game.settle!(engine) if engine.terminal_state?

    redirect_to @game
  end

  def split
    engine = @game.engine
    engine.split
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
