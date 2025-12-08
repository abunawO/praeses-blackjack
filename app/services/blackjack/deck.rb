module Blackjack
  class Deck
    attr_reader :cards

    # Build a deck; default is a freshly shuffled standard deck.
    def initialize(cards = nil)
      @cards = cards || build_standard_deck
    end

    # Convenience factory for a new standard deck.
    def self.standard
      new
    end

    # Shuffle the deck in place and return self for chaining.
    def shuffle!
      cards.shuffle!
      self
    end

    # Remove and return the top card.
    def draw
      cards.pop
    end

    # Current number of cards left.
    def size
      cards.size
    end

    # Serialize the deck to a hash.
    def to_h
      { "cards" => cards.map(&:to_h) }
    end

    # Rehydrate a deck from a serialized hash.
    def self.from_h(hash)
      card_objs = hash["cards"].map { |c| Card.from_h(c) }
      new(card_objs)
    end

    private

    # Build a standard 52-card deck and shuffle it.
    def build_standard_deck
      Card::SUITS.flat_map do |suit|
        Card::RANKS.map { |rank| Card.new(rank: rank, suit: suit) }
      end.shuffle
    end
  end
end
