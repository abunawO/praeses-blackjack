require "test_helper"

class Blackjack::GameEngineTest < ActiveSupport::TestCase
  def card(rank, suit)
    Blackjack::Card.new(rank: rank, suit: suit)
  end

  def build_engine(player_cards:, dealer_cards:, deck_cards: [], player_hands: nil)
    Blackjack::GameEngine.new(
      deck: Blackjack::Deck.new(deck_cards),
      player_hand: player_hands ? nil : Blackjack::Hand.new(player_cards),
      player_hands: player_hands,
      dealer_hand: Blackjack::Hand.new(dealer_cards)
    )
  end

  test "start_new_game deals two cards each" do
    engine = Blackjack::GameEngine.start_new_game

    assert_equal 2, engine.player_hand.size
    assert_equal 2, engine.dealer_hand.size
    assert_equal 48, engine.deck.size
  end

  test "hit_player marks player bust when exceeding 21" do
    engine = build_engine(
      player_cards: [card("K", "spades"), card("9", "hearts")],
      dealer_cards: [card("10", "clubs"), card("7", "diamonds")],
      deck_cards: [card("5", "hearts")]
    )

    engine.hit_player

    assert_equal :player_bust, engine.state
    assert engine.player_hand.bust?
  end

  test "stand determines winner when dealer already higher" do
    engine = build_engine(
      player_cards: [card("10", "spades"), card("7", "hearts")],
      dealer_cards: [card("10", "clubs"), card("8", "diamonds")]
    )

    engine.stand

    assert_equal :dealer_win, engine.state
  end

  test "stand can cause dealer to bust after drawing" do
    engine = build_engine(
      player_cards: [card("10", "spades"), card("8", "hearts")],
      dealer_cards: [card("10", "clubs"), card("6", "diamonds")],
      deck_cards: [card("10", "hearts")]
    )

    engine.stand

    assert_equal :dealer_bust, engine.state
  end

  test "double_down draws one card and then resolves" do
    engine = build_engine(
      player_cards: [card("9", "spades"), card("2", "hearts")],
      dealer_cards: [card("10", "clubs"), card("6", "diamonds")],
      deck_cards: [card("10", "hearts"), card("2", "clubs")]
    )

    engine.double_down

    assert engine.doubled_down
    assert_equal 3, engine.player_hand.size
    assert engine.terminal_state?
  end

  test "double_down busts player after one card" do
    engine = build_engine(
      player_cards: [card("K", "spades"), card("9", "hearts")],
      dealer_cards: [card("10", "clubs"), card("6", "diamonds")],
      deck_cards: [card("5", "hearts")]
    )

    engine.double_down

    assert_equal :player_bust, engine.state
    assert engine.terminal_state?
  end

  test "split creates two hands and deals one card to each" do
    engine = build_engine(
      player_cards: [card("8", "spades"), card("8", "hearts")],
      dealer_cards: [card("10", "clubs"), card("6", "diamonds")],
      deck_cards: [card("2", "clubs"), card("3", "diamonds"), card("4", "hearts")]
    )

    engine.split

    assert_equal 2, engine.player_hands.size
    assert_equal 2, engine.player_hands.first.size
    assert_equal 2, engine.player_hands.last.size
  end

  test "split advances through both hands and resolves with dealer play" do
    engine = build_engine(
      player_cards: [card("8", "spades"), card("8", "hearts")],
      dealer_cards: [card("10", "clubs"), card("6", "diamonds")],
      deck_cards: [card("9", "hearts"), card("3", "diamonds"), card("2", "clubs")]
    )

    engine.split
    engine.stand # finish hand 1
    engine.stand # finish hand 2 -> triggers dealer_play

    assert_equal :dealer_bust, engine.state
    assert engine.hand_results.all?
    assert engine.terminal_state?
  end
end
