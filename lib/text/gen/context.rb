# frozen_string_literal: true

module Text
  module Gen
    # Keep the context for one run.
    class Context
      attr_reader :store, :depth

      def initialize(store:, filters: nil, meta: nil, max_recursion: 10)
        @depth = 0
        @store = store

        # Request filters are added to the top level builder
        @filters = (filters || []).map { |hsh| Filter.build(hsh, 1) }.compact
        @meta = meta
        @keys = []
        @strategy_stack = []
        @remembered = []
        @max_recursion = max_recursion
      end

      def descend!(builder)
        @depth += 1
        @keys << builder["key"]
        @strategy_stack << (builder["strategy"] || "random").split(":", 2)
        raise MaxRecursionError if @depth > @max_recursion
      end

      def ascend!
        @depth -= 1
        @keys.pop
        @strategy_stack.pop
      end

      def with_filters(filters, offset: 0)
        count = 0
        (filters || []).each do |hsh|
          filter = Filter.build(hsh, depth + offset)
          next unless filter

          count += 1
          @filters << filter
        end

        begin
          yield
        ensure
          @filters.pop(count)
        end
      end

      def current_key
        @keys.last
      end

      def current_strategy
        @strategy_stack.last&.first || "random"
      end

      def current_modifier
        @strategy_stack.last&.[](1)
      end

      def remember(result)
        @remembered << [current_key, result]
        result
      end

      def remembered(key = nil)
        key ||= current_key
        @remembered.select {|k, _r| k == key }.map(&:last)
      end

      def remember_checkpoint
        @remembered.length
      end

      def restore_remember(checkpoint)
        @remembered = @remembered[0...checkpoint]
      end

      def apply_builder_filters(builder)
        @filters.each do |filter|
          builder = filter.builder(self, builder) if filter.respond_to?(:builder)
          return unless builder
          return builder if builder.is_a?(Text::Gen::Result)
        end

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
          next unless filter.respond_to?(:result)
          next if result.filter_match?(filter.component_key)

          result = filter.result(self, result)
          return unless result
        end

        result
      end
    end
  end
end
