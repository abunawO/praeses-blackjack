module Blackjack
  class GameEngine
    attr_reader :deck, :player_hand, :dealer_hand
    attr_accessor :state, :result_message

    STATES = %i[
      in_progress
      player_bust
      dealer_bust
      player_win
      dealer_win
      push
    ].freeze

    # Build an engine with provided deck/hands/state.
    def initialize(deck:, player_hand:, dealer_hand:, state: :in_progress, result_message: nil)
      @deck           = deck
      @player_hand    = player_hand
      @dealer_hand    = dealer_hand
      @state          = state
      @result_message = result_message
    end

    # Factory for a new game: standard 52-card deck, shuffled, deal 2 cards each
    def self.start_new_game
      deck = Deck.standard.shuffle!
      player = Hand.new
      dealer = Hand.new

      2.times do
        player.add_card(deck.draw)
        dealer.add_card(deck.draw)
      end

      engine = new(deck: deck, player_hand: player, dealer_hand: dealer)
      engine.evaluate_initial_state
      engine
    end

    # Resolve immediate blackjack outcomes after initial deal.
    def evaluate_initial_state
      if player_hand.blackjack? && dealer_hand.blackjack?
        self.state = :push
        self.result_message = "Both player and dealer have Blackjack. It's a push."
      elsif player_hand.blackjack?
        self.state = :player_win
        self.result_message = "Blackjack! Player wins."
      elsif dealer_hand.blackjack?
        self.state = :dealer_win
        self.result_message = "Dealer has Blackjack. Dealer wins."
      else
        self.state = :in_progress
      end
    end

    # Player actions

    # Player draws a card; ends game on bust.
    def hit_player
      return unless in_progress?

      player_hand.add_card(deck.draw)

      if player_hand.bust?
        self.state = :player_bust
        self.result_message = "Player busts with #{player_hand.best_value}. Dealer wins."
      end
    end

    # Player stands; dealer plays out hand.
    def stand
      return unless in_progress?

      dealer_play
      determine_winner unless terminal_state?
    end

    # Dealer hits until 17 or greater
    def dealer_play
      while dealer_hand.best_value < 17
        dealer_hand.add_card(deck.draw)
      end

      if dealer_hand.bust?
        self.state = :dealer_bust
        self.result_message = "Dealer busts with #{dealer_hand.best_value}. Player wins."
      end
    end

    # True while the game has not reached a terminal state.
    def in_progress?
      state == :in_progress
    end

    # True when the game is complete.
    def terminal_state?
      state != :in_progress
    end

    # Compare totals and set winner if game is still active.
    def determine_winner
      return if terminal_state?

      player_total = player_hand.best_value
      dealer_total = dealer_hand.best_value

      if player_total > dealer_total
        self.state = :player_win
        self.result_message = "Player wins #{player_total} vs #{dealer_total}."
      elsif dealer_total > player_total
        self.state = :dealer_win
        self.result_message = "Dealer wins #{dealer_total} vs #{player_total}."
      else
        self.state = :push
        self.result_message = "It's a push at #{player_total}."
      end
    end

    # Serialization helpers for persisting to the games table

    # Serialize engine state for persistence.
    def to_h
      {
        "deck"           => deck.to_h,
        "player_hand"    => player_hand.to_h,
        "dealer_hand"    => dealer_hand.to_h,
        "state"          => state.to_s,
        "result_message" => result_message
      }
    end

    # Rehydrate engine state from a serialized hash.
    def self.from_h(hash)
      new(
        deck: Deck.from_h(hash["deck"]),
        player_hand: Hand.from_h(hash["player_hand"]),
        dealer_hand: Hand.from_h(hash["dealer_hand"]),
        state: (hash["state"] || "in_progress").to_sym,
        result_message: hash["result_message"]
      )
    end
  end
end
