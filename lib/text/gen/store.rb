# frozen_string_literal: true

module Text
  module Gen
    # Store is a local cache of a builder that is persistent per store
    # to save time on database lookups or transformations.
    class Store
      NOT_FOUND_BUILDER = {
        "strategy" => "sample",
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

        keys = key.split("+")
        builders = keys.map do |key|
          builder = @lookup.call(key)
          builder = not_found(key) unless builder
          builder
        end

        builder = merge_builders(builders) if builders.length > 1
        add(key, builder.merge("key" => key.to_s.downcase))
      end

      def merge_builders(builders)
        all_filters = builders.map { |b| b["filters"] }.flatten
        all_meta = builders.inject({}) { |b, acc| acc = Text::Gen::Meta.merge_meta(acc, b["meta"]) }
        all_items = builders.map { |b| b["items"] }.flatten
        strategy = builders.all? {|b| b["strategy"] == "weighted" } ? "weighted" : "sample"
        {
          "strategy" => strategy,
          "filters" => all_filters,
          "meta" => all_meta,
          "items" => all_items,
        }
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
