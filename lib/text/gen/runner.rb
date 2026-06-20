# frozen_string_literal: true

require "dice_nom_shim"
require "json"

module Text
  module Gen
    # Runner generates results from the builder that is found with the given key.
    class Runner
      attr_reader :key, :lookup, :max_attempts, :max_recursion, :filters, :meta

      def initialize(key:, lookup:, max_recursion: 10, max_attempts: 10, filters: [], meta: {})
        @key = key.to_s.downcase
        @lookup = lookup
        @filters = filters
        @meta = meta
        @max_attempts = max_attempts
        @max_recursion = max_recursion
      end

      def run(count: 1)
        store = Store.new(lookup)
        builder = store.fetch(key)
        raise NoBuilderMatched, "{builder `#{key}` not found}" unless builder

        context = Context.new(store:, filters:, meta:, max_recursion:)
        ResultAccumulator.accumulate(count:, max_attempts:) do
          run_builder(context, builder)
        end
      end

      # A builder is hash with a key field, items, filters, and meta
      def run_builder(context, builder)
        context.descend!(builder)
        checkpoint = context.remember_checkpoint
        context.with_filters(builder["filters"]) do
          builder = context.apply_builder_filters(builder)
          unless builder
            context.restore_remember(checkpoint)
            return
          end

          # Filter mapping of builder to result is allowed
          return builder if builder.is_a?(Result)

          result = builder.is_a?(Result) ? builder : run_items(context, builder["items"])
          unless result
            context.restore_remember(checkpoint)
            return
          end

          result.merge_meta(builder["meta"])
          result = context.apply_result_filters(result)
          unless result
            context.restore_remember(checkpoint)
            return
          end

          context.restore_remember(checkpoint)
          context.remember(result)
        end
      ensure
        context.ascend!
      end

      def run_items(context, items)
        items = context.apply_item_list_filters(items)
        return if items.empty?

        case context.current_strategy
        when "sample"
          run_random_item(context, items)
        when "sequence"
          run_item_sequence(context, items)
        else
          run_weighted_items(context, items)
        end
      end

      def run_item_sequence(context, items)
        results = items.map do |item|
          weight = item["weight"]&.to_i || 100
          next unless rand(100) < weight.clamp(1, 100)

          ResultAccumulator.accumulate(count: 1, max_attempts: @max_attempts) do
            run_item(context, item)
          end.first
        end

        results = results.compact
        return if results.empty?

        Result.merge(results, separator: context.current_modifier, type: :sequence)
      end

      def run_weighted_items(context, items)
        total_weight = calculate_total_weight(context, items)
        dice = context.current_modifier
        rand_weight = if dice.nil? || dice.empty? || dice == "*"
                        rand(total_weight)
                      else
                        total, count = random_from_dice(dice)
                        total - count # convert to 0-indexed
                      end
        return if rand_weight > total_weight

        current_weight = 0
        item = items.find do |item|
          current_weight += [item.fetch("weight", 1).to_i, 1].max
          current_weight > rand_weight
        end

        run_item(context, item)
      end

      def run_random_item(context, items)
        item = random_item(items, dice: context.current_modifier)
        return unless item

        run_item(context, item)
      end

      def random_item(items, dice: nil)
        return items.sample if dice.nil? || dice.empty? || dice == "*"

        total, count = random_from_dice(dice)
        index = total - count # convert to 0-indexed
        raise NoItemMatched("roll #{total} exceeds #{items.length}") if index >= items.length

        items[index]
      end

      def run_item(context, item)
        item = context.apply_item_filters(item)
        return unless item

        # Filter mapping of item to result is allowed
        return item if item.is_a?(Result)

        context.with_filters(item["filters"]) do
          results = item["segments"].map { |seg| run_segment(context, seg) }
          return if results.any?(&:nil?) || results.empty?

          result = Result.merge(results,
                                value: item["value"],
                                multiplier: item["multiplier"],
                                meta: item["meta"],
                                type: context.current_key)
          context.apply_result_filters(result)
        end
      end

      def run_segment(context, seg)
        # Note, a filter may expand a segment into multiple segments
        segments = context.apply_segment_filters(seg)
        return if segments.nil?

        # Filter mapping of segment to result is allowed
        return segments if segments.is_a?(Result)

        results = segments.map { |seg| run_simple_segment(context, seg) }.compact
        return if results.empty?

        return results[0] if results.length == 1

        Result.merge(results, type: "segment expansion")
      end

      def run_simple_segment(context, seg)
        case seg["type"]
        when "dice"
          run_dice_segment(seg)
        when "number"
          run_number_segment(seg)
        when "reference"
          run_reference_segment(context, seg)
        else
          Result.new(text: seg["text"], value: seg["value"], type: :constant)
        end
      end

      def run_dice_segment(seg)
        total, = random_from_dice(seg["text"])
        Result.new(text: total.to_s, multiplier: total, type: :dice)
      end

      def run_number_segment(seg)
        num = seg["text"].to_i
        Result.new(text: num.to_s, multiplier: num, type: :number)
      end

      def run_reference_segment(context, seg)
        key = seg["text"]

        builder = context.store.fetch(key)
        return unless builder

        # Offset by one to ensure the segment filters are applied to the builder
        context.with_filters(seg["filters"], offset: 1) do
          run_builder(context, builder)
        end
      end

      def calculate_weight(context, item)
        weight = item["weight"]
        if weight == "*"
          reference = item["segments"]&.find { |s| s["type"] == "reference" }
          key = reference&.fetch("text")
          weight = lookup_and_count_items(context, key)
        end

        [weight.to_i, 1].max
      end

      def lookup_and_count_items(context, key)
        return 0 unless key

        builder = context.store.fetch(key)
        return 0 unless builder

        builder["items"]&.size || 1
      end

      def calculate_total_weight(context, items)
        sum = 0
        items.each do |item|
          weight = calculate_weight(context, item)
          item["weight"] = weight
          sum += weight
        end
        sum
      end

      def random_from_dice(text)
        rolled = DiceNomShim.roll(text)
        parsed = JSON.parse(rolled).first["lhs"]

        # Keep tracks the dice that weren't discarded
        count = parsed["values"].select { |v| v["keep"] }.count
        total = parsed["total"]
        [total, count]
      end
    end
  end
end
