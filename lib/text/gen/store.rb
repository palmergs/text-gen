# frozen_string_literal: true

module Text
  module Gen
    # Store is a local cache of a builder that is persistent per store
    # to save time on database lookups or transformations.
    class Store
      def initialize
        @store = {}
      end

      def find(key)
        @store[key.to_s.downcase]
      end

      def add(key, builder)
        @store[key.to_s.downcase] = builder
      end

      def to_h
        @store
      end
    end
  end
end
