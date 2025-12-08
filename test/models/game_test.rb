require "test_helper"

class GameTest < ActiveSupport::TestCase
  def sample_deck_hash
    { "cards" => [{ "rank" => "2", "suit" => "hearts" }] }
  end

  def sample_hand_hash
    { "cards" => [{ "rank" => "A", "suit" => "spades" }, { "rank" => "K", "suit" => "clubs" }] }
  end

  test "engine rebuilds state from persisted JSON" do
    game = Game.create!(
      state: "in_progress",
      deck: sample_deck_hash,
      player_hand: sample_hand_hash,
      dealer_hand: sample_hand_hash,
      result: "Playing"
    )

    engine = game.engine

    assert_kind_of Blackjack::GameEngine, engine
    assert_equal :in_progress, engine.state
    assert_equal 2, engine.player_hand.cards.size
  end

  test "update_from_engine! saves engine state to record" do
    game = Game.create!(
      state: "in_progress",
      deck: sample_deck_hash,
      player_hand: sample_hand_hash,
      dealer_hand: sample_hand_hash,
      result: nil
    )

    engine = Blackjack::GameEngine.new(
      deck: Blackjack::Deck.new([Blackjack::Card.new(rank: "5", suit: "diamonds")]),
      player_hand: Blackjack::Hand.new([Blackjack::Card.new(rank: "10", suit: "spades")]),
      dealer_hand: Blackjack::Hand.new([Blackjack::Card.new(rank: "9", suit: "hearts")]),
      state: :player_win,
      result_message: "Player wins"
    )

    game.update_from_engine!(engine)
    game.reload

    assert_equal "player_win", game.state
    assert_equal "Player wins", game.result
    assert_equal 1, game.player_hand["cards"].size
    assert_equal 1, game.dealer_hand["cards"].size
  end
end
