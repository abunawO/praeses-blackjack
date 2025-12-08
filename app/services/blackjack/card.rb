module Blackjack
  class Card
    attr_reader :rank, :suit

    RANKS = %w[2 3 4 5 6 7 8 9 10 J Q K A].freeze
    SUITS = %w[hearts diamonds clubs spades].freeze

    # Build a card with the given rank and suit.
    def initialize(rank:, suit:)
      @rank = rank
      @suit = suit
    end

    # Base value for non-Ace ranks.
    # Aces are handled specially in Hand.
    def value
      return 10 if %w[J Q K].include?(rank)
      return rank.to_i if rank =~ /\A\d+\z/
      return 1 if rank == "A"

      raise "Unknown rank: #{rank}"
    end

    # True when this card is an Ace.
    def ace?
      rank == "A"
    end

    # Serialization helpers for storing as JSON
    # Serialize to a simple hash for persistence.
    def to_h
      { "rank" => rank, "suit" => suit }
    end

    # Rehydrate a card from a serialized hash.
    def self.from_h(hash)
      new(rank: hash["rank"], suit: hash["suit"])
    end

    # Human-friendly label for display.
    def to_s
      "#{rank} of #{suit}"
    end
  end
end
