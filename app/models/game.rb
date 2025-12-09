class Game < ApplicationRecord
  # Build an engine from persisted state.
  def engine
    hands_data = player_hand
    if hands_data.is_a?(Hash) && hands_data["hands"]
      hands_array = hands_data["hands"] || []
      current_index = hands_data["current_hand_index"] || 0
      hand_results = hands_data["hand_results"] || Array.new(hands_array.size)
      doubled_down = hands_data["doubled_down"] || false
    else
      hands_array = hands_data.is_a?(Array) ? hands_data : [hands_data].compact
      current_index = 0
      hand_results = Array.new(hands_array.size)
      doubled_down = false
    end

    Blackjack::GameEngine.from_h(
      "deck" => deck,
      "player_hands" => hands_array,
      "dealer_hand" => dealer_hand,
      "state" => state,
      "result_message" => result,
      "current_hand_index" => current_index,
      "hand_results" => hand_results,
      "doubled_down" => doubled_down
    )
  rescue StandardError
    Blackjack::GameEngine.start_new_game
  end

  # Persist engine state back to this record.
  def update_from_engine!(engine)
    data = engine.to_h
    new_bet_amount = engine.doubled_down ? bet_amount.to_i * 2 : bet_amount
    update!(
      deck: data["deck"],
      player_hand: {
        "hands" => data["player_hands"],
        "current_hand_index" => data["current_hand_index"],
        "hand_results" => data["hand_results"],
        "doubled_down" => data["doubled_down"]
      },
      dealer_hand: data["dealer_hand"],
      state: data["state"],
      result: data["result_message"],
      bet_amount: new_bet_amount
    )
  end

  def settle!(engine)
    return unless engine.terminal_state?

    bet = bet_amount.to_i
    balance = player_balance.to_i

    case engine.state
    when :player_win
      payout = engine.player_blackjack? && !engine.dealer_blackjack? ? (bet * 3 / 2.0).round : bet
      balance += payout
    when :dealer_bust
      balance += bet
    when :dealer_win, :player_bust
      balance -= bet
    when :push
      balance += 0
    end

    update!(player_balance: balance)
  end
end
