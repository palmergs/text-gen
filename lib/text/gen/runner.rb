# frozen_string_literal: true

require "dice_nom_shim"
require "json"

module Text
  module Gen
    # Runner generates results from the builder that is found with the given key.
    class Runner
      attr_reader :key, :lookup, :max_attempts, :max_recursion
      attr_accessor :unique, :locale, :store

      def initialize(key:, lookup:, max_recursion: 10, max_attempts: 10, request_filters: [])
        @key = key.to_s.downcase
        @lookup = lookup
        @locale = nil
        @store = Store.new
        @unique = false
        @request_filters = request_filters
        @max_attempts = max_attempts
        @max_recursion = max_recursion
        populate_replace
      end

      def unique?
        @unique
      end

      # A filter of type "replace:key:value" creates a temporary builder
      # that always returns the given value.
      def populate_replace
        @request_filters.each do |f|
          store.add(f["key"], Filter.constant_builder(f["key"], f["value"])) if f["type"] == "replace"
        end
      end

      def run(count: 1)
        builder = fetch_builder(key)
        return Array.new(count, error_result("{builder `#{key}` not found}")) unless builder

        ResultAccumulator.accumulate(unique: unique?, count: count, max_attempts: max_attempts) do
          run_builder(key, builder, @request_filters, 0)
        end
      end

      def investigate
        visit_and_recurse(key, 0).sort.uniq
      end

      # Returns a hash of all available filters with their parameters.
      # Filters requiring explicit parameters will have an array of parameter names.
      # Filters without parameters will have an empty array.
      def available_filters
        Filter.available_filters
      end

      def visit_and_recurse(key, depth)
        depth += 1
        raise MaxRecursionError if depth > max_recursion

        builder = fetch_builder(key)
        keys = [key]
        builder["items"].each do |item|
          item["segments"].each do |segment|
            if segment["type"] == "reference"
              keys << segment["text"]
              keys += visit_and_recurse(segment["text"], depth)
            end
          end
        end
        keys
      rescue => e
        [key]
      end

      def fetch_builder(key)
        builder = @store.find(key) || lookup.call(key)
        @store.add(key, builder)
        builder
      end

      # A builder is hash with a key field, items, filters, and meta
      def run_builder(key, builder, filters, depth)
        depth += 1
        raise MaxRecursionError if depth > max_recursion

        current_filters = merge_filters(builder, filters)
        current_items = apply_item_filters(builder["items"], current_filters)
        result = run_items(key, builder["strategy"], current_items, current_filters, builder["meta"], depth)
        return unless result

        result.merge_meta(builder["meta"])
        result = apply_result_function(result, current_filters)
        apply_result_filters(result, current_filters)
      end

      def error_result(text = "{error}")
        Result.new(text:, type: :error)
      end

      def run_items(key, strategy, items, filters, meta, depth)
        case strategy
        when "sequence"
          run_item_sequence(key, items, filters, meta, depth)
        when "weighted"
          run_weighted_items(key, items, meta, depth)
        else
          run_random_item(key, strategy, items, meta, depth)
        end
      rescue StandardError => e
        error_result("{#{e.class.name}:#{e.message}}")
      end

      def random_item(strategy, items)
        return items.sample if strategy.nil? || strategy.empty? || strategy == "random"

        total, count = random_from_dice(strategy)
        index = total - count # convert to 0-indexed
        raise NoItemMatched("roll #{total} exceeds #{items.length}") if index >= items.length

        items[index]
      end

      def run_random_item(key, strategy, items, meta, depth)
        item = random_item(strategy, items)
        result = run_item(key, item, depth)
        return unless result

        result.merge_meta(meta)
        result
      end

      def run_item_sequence(key, items, filters, meta, depth)
        results = items.map { |item| run_item(key, item, depth) }.compact
        return if results.empty?

        Result.merge(results, filters:, meta:, type: :sequence)
      end

      def run_weighted_items(key, items, meta, depth)
        total_weight = items.sum { |item| [item.fetch("weight", 1).to_i, 1].max }
        rand_weight = rand(total_weight)
        current_weight = 0
        item = items.find do |item|
          current_weight += [item.fetch("weight", 1).to_i, 1].max
          current_weight > rand_weight
        end
        result = run_item(key, item, depth)
        return unless result

        result.merge_meta(meta)
        result
      end

      def run_item(key, item, depth)
        locale_item = Filter.replace_locale(item, locale)
        item = locale_item || item

        results = item["segments"].map { |seg| run_segment(seg, depth) }
        result = Result.merge(results,
                              value: item["value"],
                              multiplier: item["multiplier"],
                              filters: item["filters"],
                              meta: item["meta"],
                              type: key)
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

      def random_from_dice(text)
        rolled = DiceNomShim.roll(text)
        parsed = JSON.parse(rolled).first["lhs"]
        count = parsed["values"].size
        total = parsed["total"]
        [total, count]
      end

      def run_dice_segment(seg)
        total, = random_from_dice(seg["text"])
        Result.new(text: total.to_s, multiplier: total, type: :dice)
      end

      def run_number_segment(seg)
        num = seg["text"].to_i
        Result.new(text: num.to_s, multiplier: num, type: :number)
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
        Filter.functions(result, filters, lookup: lookup)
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
