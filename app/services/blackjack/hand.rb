module Blackjack
  class Hand
    attr_reader :cards

    # Start a hand with an optional array of cards.
    def initialize(cards = [])
      @cards = cards
    end

    # Add a card to this hand.
    def add_card(card)
      cards << card
    end

    # Number of cards in the hand.
    def size
      cards.size
    end

    # All possible totals considering Aces as 1 or 11
    def values
      base_total = cards.sum(&:value)
      ace_count  = cards.count(&:ace?)

      possible_totals = [base_total]
      ace_count.times do
        base_total += 10 # upgrading one Ace from 1 -> 11 adds +10
        possible_totals << base_total
      end

      possible_totals.uniq
    end

    # Highest valid total <= 21, otherwise the lowest total.
    def best_value
      valid = values.select { |v| v <= 21 }
      return valid.max unless valid.empty?

      values.min
    end

    # Whether the hand exceeds 21.
    def bust?
      best_value > 21
    end

    # True when the hand is a two-card 21.
    def blackjack?
      cards.size == 2 && best_value == 21
    end

    # Serialize hand to a hash.
    def to_h
      { "cards" => cards.map(&:to_h) }
    end

    # Rehydrate a hand from a serialized hash.
    def self.from_h(hash)
      card_objs = hash["cards"].map { |c| Card.from_h(c) }
      new(card_objs)
    end
  end
end
