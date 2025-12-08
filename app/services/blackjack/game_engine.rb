module Blackjack
  class GameEngine
    attr_reader :deck, :player_hands, :dealer_hand, :doubled_down, :current_hand_index, :hand_results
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
    def initialize(deck:, player_hand: nil, player_hands: nil, dealer_hand:, state: :in_progress, result_message: nil, doubled_down: false, current_hand_index: 0, hand_results: nil)
      @deck           = deck
      @player_hands   = (player_hands || [ player_hand ]).compact
      @player_hands   = [ Hand.new ] if @player_hands.empty?
      @dealer_hand    = dealer_hand
      @state          = state
      @result_message = result_message
      @doubled_down   = doubled_down
      @current_hand_index = [ current_hand_index, @player_hands.size - 1 ].min
      @hand_results   = hand_results || Array.new(@player_hands.size)
    end

    # Factory for a new game: standard 52-card deck, shuffled, deal 2 cards each
    def self.start_new_game
      deck = Deck.standard.shuffle!
      player = Hand.new
      dealer = Hand.new

      # Deal order: player up, dealer up, player up, dealer hole.
      player.add_card(deck.draw)
      dealer.add_card(deck.draw)
      player.add_card(deck.draw)
      dealer.add_card(deck.draw)

      engine = new(deck: deck, player_hand: player, dealer_hand: dealer)
      engine.evaluate_initial_state
      engine
    end

    # Resolve immediate blackjack outcomes after initial deal.
    def evaluate_initial_state
      if player_hand.blackjack? && dealer_hand.blackjack?
        self.state = :push
        self.result_message = "Both player and dealer have Blackjack. It's a tie with both having Blackjack."
      elsif player_hand.blackjack?
        self.state = :player_win
        self.result_message = "Player has Blackjack."
      elsif dealer_hand.blackjack?
        self.state = :dealer_win
        self.result_message = "Dealer has Blackjack."
      else
        self.state = :in_progress
      end
    end

    def player_hands?
      true
    end

    def player_hand
      player_hands.first
    end

    def current_player_hand
      player_hands[current_hand_index]
    end

    def multiple_hands?
      player_hands.size > 1
    end

    def split
      return unless in_progress?
      return unless player_hands.size == 1
      return unless current_player_hand.size == 2
      return unless current_player_hand.cards.first.rank == current_player_hand.cards.last.rank

      first_card, second_card = current_player_hand.cards
      first_hand = Hand.new([ first_card ])
      second_hand = Hand.new([ second_card ])

      first_hand.add_card(deck.draw)
      second_hand.add_card(deck.draw)

      @player_hands = [ first_hand, second_hand ]
      @hand_results = Array.new(@player_hands.size)
      @current_hand_index = 0
    end

    def player_blackjack?
      current_player_hand.blackjack?
    end

    def dealer_blackjack?
      dealer_hand.blackjack?
    end

    def double_down
      return unless in_progress?
      return unless current_player_hand.size == 2

      @doubled_down = true
      current_player_hand.add_card(deck.draw)

      if current_player_hand.bust?
        self.state = :player_bust
        self.result_message = "Player busts after double down with #{current_player_hand.best_value}. Dealer wins."
        hand_results[current_hand_index] = :player_bust
        advance_or_finish
        return
      end

      stand
    end

    # Player actions

    # Player draws a card; ends game on bust.
    def hit_player
      return unless in_progress?

      current_player_hand.add_card(deck.draw)

      if current_player_hand.bust?
        self.state = :player_bust
        self.result_message = "Player busts with #{current_player_hand.best_value}. Dealer wins."
        hand_results[current_hand_index] = :player_bust
        advance_or_finish
      end
    end

    # Player stands; dealer plays out hand.
    def stand
      return unless in_progress?

      hand_results[current_hand_index] ||= :pending
      advance_or_finish
    end

    # Dealer hits on 16 or less, stands on 17 or more (including soft 17).
    def dealer_play
      while dealer_hand.best_value <= 16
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

      player_total = current_player_hand.best_value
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
        "player_hands"   => player_hands.map(&:to_h),
        "dealer_hand"    => dealer_hand.to_h,
        "state"          => state.to_s,
        "result_message" => result_message,
        "doubled_down"   => doubled_down,
        "current_hand_index" => current_hand_index,
        "hand_results" => hand_results
      }
    end

    # Rehydrate engine state from a serialized hash.
    def self.from_h(hash)
      raw_player_hands = hash["player_hands"]
      player_hands = if raw_player_hands
        Array(raw_player_hands).map { |h| Hand.from_h(h) }
      else
        [ Hand.from_h(hash["player_hand"]) ]
      end
      player_hands = [ Hand.new ] if player_hands.empty?

      new(
        deck: Deck.from_h(hash["deck"]),
        player_hands: player_hands,
        dealer_hand: Hand.from_h(hash["dealer_hand"]),
        state: (hash["state"] || "in_progress").to_sym,
        result_message: hash["result_message"],
        doubled_down: hash["doubled_down"] || false,
        current_hand_index: hash["current_hand_index"] || 0,
        hand_results: hash["hand_results"] || Array.new(player_hands.size)
      )
    end

    private

    def advance_or_finish
      if current_hand_index < player_hands.size - 1
        @current_hand_index += 1
        self.state = :in_progress
        self.result_message = nil
        return
      end

      finish_round
    end

    def finish_round
      pending_indices = hand_results.each_index.select { |i| hand_results[i].nil? || hand_results[i] == :pending }
      dealer_play if pending_indices.any?

      player_hands.each_with_index do |hand, idx|
        next if hand_results[idx] == :player_bust

        player_total = hand.best_value
        dealer_total = dealer_hand.best_value

        if dealer_hand.bust?
          hand_results[idx] = :dealer_bust
          self.state = :dealer_bust
          self.result_message = "Dealer busts with #{dealer_total}. Player wins."
        elsif player_total > dealer_total
          hand_results[idx] = :player_win
          self.state = :player_win
          self.result_message = "Player wins #{player_total} vs #{dealer_total}."
        elsif dealer_total > player_total
          hand_results[idx] = :dealer_win
          self.state = :dealer_win
          self.result_message = "Dealer wins #{dealer_total} vs #{player_total}."
        else
          hand_results[idx] = :push
          self.state = :push
          self.result_message = "It's a push at #{player_total}."
        end
      end
    end
  end
end
