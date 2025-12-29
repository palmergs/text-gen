# frozen_string_literal: true

require "dice_nom_shim"
require "json"

module Text
  module Gen
    # ResultAccumulator handles accumulating results with attempt tracking
    class ResultAccumulator
      class << self
        def accumulate(unique:, count:, max_attempts:, &block)
          new(unique: unique, count: count, max_attempts: max_attempts).accumulate(&block)
        end
      end

      def initialize(unique:, count:, max_attempts:)
        @unique = unique
        @count = count
        @max_attempts = max_attempts
        @results = unique ? {} : []
        @attempts = max_attempts * count
      end

      def accumulate(&block)
        while @results.size < @count
          result = block.call
          add_result(result) if result

          @attempts -= 1
          raise MaxAttemptsError if @attempts.zero?
        end

        @results.map { |_, v| v }
      end

      private

      def add_result(result)
        if @unique
          @results[result.text] = result
        else
          @results << [result.text, result]
        end
      end
    end

    # AltLookup handles alternative filter lookups
    class AltLookup
      def initialize(request_filters)
        @filters = {}
        populate(request_filters)
      end

      def key?(key)
        @filters.key?(key)
      end

      def [](key)
        @filters[key]
      end

      private

      def populate(request_filters)
        request_filters.each do |f|
          next unless f["type"] == "alt"

          k = f["key"]
          v = f["value"]
          raise FilterError, "Invalid alt filter" if k.nil? || v.nil? || k.empty?

          (@filters[k.to_s.downcase] ||= []) << v
        end
      end
    end

    # Runner generates results from the builder that is found with the given key.
    class Runner
      attr_reader :key, :locale, :lookup, :store, :max_attempts, :max_recursion

      def initialize(
        key:,
        lookup:,
        locale: nil,
        unique: false,
        max_recursion: 10,
        max_attempts: 10,
        request_filters: []
      )
        @key = key.to_s.downcase
        @lookup = lookup
        @locale = locale
        @store = Store.new
        @unique = unique
        @request_filters = request_filters
        @max_attempts = max_attempts
        @max_recursion = max_recursion
        @alt_lookup = AltLookup.new(request_filters)
      end

      def unique?
        @unique
      end

      def run(count: 1)
        builder = fetch_builder(key)

        ResultAccumulator.accumulate(unique: unique?, count: count, max_attempts: max_attempts) do
          run_builder(key, builder, @request_filters, 0)
        end
      end

      def fetch_builder(key)
        builder = store.find(key) || lookup.call(key)
        store.add(key, builder)
        builder
      end

      # A builder is hash with a key field, items, filters, and meta
      def run_builder(key, builder, filters, depth)
        depth += 1
        raise MaxRecursionError if depth > max_recursion

        alt_result = alt_result_for(key, builder)
        return alt_result if alt_result

        current_filters = merge_filters(builder, filters)
        current_items = apply_item_filters(builder["items"], current_filters)

        result = run_items(builder["strategy"], current_items, current_filters, builder["meta"], depth)
        result.merge_meta(builder["meta"])
        result = apply_result_function(result, current_filters)
        apply_result_filters(result, current_filters)
      end

      def run_items(strategy, items, filters, meta, depth)
        case strategy
        when "sequence"
          sep = Filter.separator(filters)
          run_item_sequence(items, sep, meta, depth)
        when "weighted"
          run_weighted_items(items, meta, depth)
        else
          run_random_item(items, meta, depth)
        end
      end

      def run_random_item(items, meta, depth)
        result = run_item(items.sample, depth)
        result.merge_meta(meta)
        result
      end

      def run_item_sequence(items, filters, meta, depth)
        results = items.map { |item| run_item(item, depth) }
        Result.merge(results, filters, meta, type: :sequence)
      end

      def run_weighted_items(items, meta, depth)
        total_weight = items.sum { |item| item.fetch("weight", 1).to_i }
        rand_weight = rand(total_weight)
        current_weight = 0
        item = items.find do |item|
          current_weight += item["weight"]
          current_weight > rand_weight
        end
        result = run_item(item, depth)
        result.merge_meta(meta)
        result
      end

      def run_item(item, depth)
        locale_result = locale_result_for(item)
        return locale_result if locale_result

        results = item["segments"].map { |seg| run_segment(seg, depth) }
        sep = Filter.separator(item["filters"])
        result = Result.merge(results, sep)
        result.merge_meta(item["meta"])
        result = apply_result_function(result, item["filters"])
        apply_result_filters(result, item["filters"])
      end

      def run_segment(seg, depth)
        case seg["type"]
        when "dice"
          run_dice_segment(seg)
        when "number"
          run_number_segment(seg)
        when "reference"
          run_reference_segment(seg, depth)
        else
          Result.new(text: seg["text"], value: seg["value"], type: :constant)
        end
      end

      def run_dice_segment(seg)
        rolled = DiceNomShim.roll(seg["text"])
        parsed = JSON.parse(rolled)
        result = parsed[0].dig("lhs", "total")
        Result.new(text: result.to_s, multiplier: result, type: :dice)
      end

      def run_number_segment(seg)
        num = seg["text"].to_i
        Result.new(text: num.to_s, value: num, type: :number)
      end

      def run_reference_segment(seg, depth)
        key = seg["text"]
        run_builder(key, fetch_builder(key), seg.fetch("filters", []), depth)
      end

      def apply_result_filters(result, filters)
        result = Filter.result_select(result, filters)
        result = Filter.result_reject(result, filters) if result
        result
      end

      def apply_result_function(result, filters)
        Filter.functions(result, filters)
      end

      def merge_filters(builder, filters)
        builder.key?("filters") ? builder["filters"] + filters : filters
      end

      def apply_item_filters(items, filters)
        items = Filter.filter_select(items, filters)
        items = Filter.filter_reject(items, filters)
        raise FilterError if items.empty?

        items
      end

      def alt_result_for(key, builder)
        return nil unless @alt_lookup.key?(builder["key"])

        Result.new(text: @alt_lookup[key], type: :alt, meta: builder["meta"])
      end

      def locale_result_for(item)
        text = Filter.replace_locale(item["meta"], locale)
        return nil unless text

        Result.new(text:, type: :locale, value: item["value"], multiplier: item["multiplier"])
      end

      def to_h
        {
          "key" => key,
          "request_filters" => request_filters,
          "request_meta" => request_meta,
          "store" => store.to_h
        }
      end

      class << self
        def from_hash(hash)
          runner = Runner.new(
            key: hash["key"],
            request_filters: hash.fetch("request_filters", [])
          )

          hash.fetch("store", {}).each do |k, b|
            runner.store.add(k, b)
          end

          runner
        end
      end
    end
  end
end
