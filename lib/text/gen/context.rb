# frozen_string_literal: true

module Text
  module Gen
    # Keep the context for one run.
    class Context
      attr_reader :store, :depth

      def initialize(store:, filters: nil, meta: nil, max_recursion: 10)
        @depth = 0
        @store = store
        @filters = (filters || []).map { |hsh| Filter.build(hsh) }.compact
        @meta = meta
        @keys = []
        @remember = Hash.new { |h, k| h[k] = [] }
        @max_recursion = max_recursion
      end

      def descend!
        @depth += 1
        raise MaxRecursionError if @depth > @max_recursion
      end

      def with_filters(filters)
        count = 0
        (filters || []).each do |hsh|
          filter = Filter.build(hsh)
          next unless filter

          count += 1
          @filters << filter
        end

        result = yield

        @filters.pop(count)
        result
      end

      def current_key
        @keys.last
      end

      def current_strategy
        @strategy || "random"
      end

      def current_modifier
        @modifier
      end

      def remember(result)
        @remember[current_key] << result
        result
      end

      def remembered(key = nil)
        @remember[key || current_key]
      end

      def apply_builder_filters(builder)
        @filters.each do |filter|
          builder = filter.builder(self, builder) if filter.respond_to?(:builder)
          return unless builder
        end

        # We do this here because a filter might change a builder's strategy or modifier
        @strategy, @modifier = (builder["strategy"] || "random").split(":")

        # We can keep track of keys visited here
        @keys << builder["key"]

        builder
      end

      def apply_item_list_filters(items)
        @filters.each do |filter|
          items = filter.items(self, items) if filter.respond_to?(:items)
          return [] if items.nil? || items.empty?
        end

        items
      end

      def apply_item_filters(item)
        @filters.each do |filter|
          item = filter.item(self, item) if filter.respond_to?(:item)
          return unless item
        end

        item
      end

      def apply_segment_filters(segment)
        @filters.each do |filter|
          segment = filter.segment(self, segment) if filter.respond_to?(:segment)
          return if segment.nil? || segment.empty?
        end

        [segment]
      end

      def apply_result_filters(result)
        @filters.each do |filter|
          result = filter.result(self, result) if filter.respond_to?(:result)
          return unless result
        end

        result
      end
    end
  end
end
