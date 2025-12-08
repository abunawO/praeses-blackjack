class Game < ApplicationRecord
  # Build an engine from persisted state.
  def engine
    Blackjack::GameEngine.from_h(
      "deck" => deck,
      "player_hand" => player_hand,
      "dealer_hand" => dealer_hand,
      "state" => state,
      "result_message" => result
    )
  end

  # Persist engine state back to this record.
  def update_from_engine!(engine)
    data = engine.to_h
    update!(
      deck: data["deck"],
      player_hand: data["player_hand"],
      dealer_hand: data["dealer_hand"],
      state: data["state"],
      result: data["result_message"]
    )
  end
end
