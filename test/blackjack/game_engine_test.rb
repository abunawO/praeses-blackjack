require "test_helper"

class Blackjack::GameEngineTest < ActiveSupport::TestCase
  def card(rank, suit)
    Blackjack::Card.new(rank: rank, suit: suit)
  end

  def build_engine(player_cards:, dealer_cards:, deck_cards: [])
    Blackjack::GameEngine.new(
      deck: Blackjack::Deck.new(deck_cards),
      player_hand: Blackjack::Hand.new(player_cards),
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
end
