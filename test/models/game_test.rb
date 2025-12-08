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
      result: "Playing",
      bet_amount: 100,
      player_balance: 1000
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
      result: nil,
      bet_amount: 100,
      player_balance: 1000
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
    assert_equal 1, game.player_hand["hands"].first["cards"].size
    assert_equal 1, game.dealer_hand["cards"].size
  end

  test "update_from_engine! doubles bet on double down" do
    game = Game.create!(
      state: "in_progress",
      deck: sample_deck_hash,
      player_hand: sample_hand_hash,
      dealer_hand: sample_hand_hash,
      result: nil,
      bet_amount: 100,
      player_balance: 1000
    )

    engine = Blackjack::GameEngine.new(
      deck: Blackjack::Deck.new,
      player_hand: Blackjack::Hand.new([Blackjack::Card.new(rank: "9", suit: "spades"), Blackjack::Card.new(rank: "2", suit: "clubs")]),
      dealer_hand: Blackjack::Hand.new([Blackjack::Card.new(rank: "10", suit: "hearts"), Blackjack::Card.new(rank: "6", suit: "diamonds")]),
      state: :player_win,
      result_message: "Player wins",
      doubled_down: true
    )

    game.update_from_engine!(engine)
    game.reload

    assert_equal 200, game.bet_amount
  end

  test "settle! pays 3:2 on player blackjack" do
    game = Game.create!(
      state: "player_win",
      deck: sample_deck_hash,
      player_hand: sample_hand_hash,
      dealer_hand: sample_hand_hash,
      result: nil,
      bet_amount: 100,
      player_balance: 1000
    )

    engine = Blackjack::GameEngine.new(
      deck: Blackjack::Deck.new,
      player_hand: Blackjack::Hand.new([Blackjack::Card.new(rank: "A", suit: "spades"), Blackjack::Card.new(rank: "K", suit: "clubs")]),
      dealer_hand: Blackjack::Hand.new([Blackjack::Card.new(rank: "9", suit: "hearts"), Blackjack::Card.new(rank: "7", suit: "diamonds")]),
      state: :player_win,
      result_message: "Player has Blackjack."
    )

    game.settle!(engine)
    game.reload

    assert_equal 1150, game.player_balance
  end

  test "settle! subtracts bet on dealer win" do
    game = Game.create!(
      state: "dealer_win",
      deck: sample_deck_hash,
      player_hand: sample_hand_hash,
      dealer_hand: sample_hand_hash,
      result: nil,
      bet_amount: 200,
      player_balance: 900
    )

    engine = Blackjack::GameEngine.new(
      deck: Blackjack::Deck.new,
      player_hand: Blackjack::Hand.new([Blackjack::Card.new(rank: "9", suit: "spades"), Blackjack::Card.new(rank: "7", suit: "clubs")]),
      dealer_hand: Blackjack::Hand.new([Blackjack::Card.new(rank: "10", suit: "hearts"), Blackjack::Card.new(rank: "8", suit: "diamonds")]),
      state: :dealer_win,
      result_message: "Dealer wins."
    )

    game.settle!(engine)
    game.reload

    assert_equal 700, game.player_balance
  end
end
