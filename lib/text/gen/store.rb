# frozen_string_literal: true

module Text
  module Gen
    # Store is a local cache of a builder that is persistent per store
    # to save time on database lookups or transformations.
    class Store
      NOT_FOUND_BUILDER = {
        "filters" => [],
        "meta" => {},
        "items" => []
      }.freeze

      def initialize(lookup)
        @lookup = lookup
        @store = {}
      end

      def find(key)
        @store[key.to_s.downcase]
      end

      def add(key, builder)
        @store[key.to_s.downcase] = builder
        builder
      end

      def clear(key)
        @store.delete(key.to_s.downcase)
      end

      def fetch(key)
        builder = find(key)
        return builder if builder

        builder = @lookup.call(key)
        return not_found(key) unless builder

        add(key, builder.merge("key" => key.to_s.downcase))
      end

      def not_found(key)
        hsh = NOT_FOUND_BUILDER.dup
        hsh["key"] = key
        hsh
      end

      def to_h
        @store
      end
    end
  end
end
