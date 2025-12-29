# frozen_string_literal: true

module Text
  module Gen
    # Runner generastes resuls from the builder that is found with the given key.
    class Runner
      attr_reader :key, :lookup, :store, :max_attempts, :max_recursion

      def initialize(
        key:,
        lookup:,
        unique: false,
        max_recursion: 10,
        max_attempts: 10,
        request_filters: []
      )
        @key = key.to_s.downcase
        @lookup = lookup
        @store = Store.new
        @unique = unique
        @request_filters = request_filters
        @max_attempts = max_attempts
        @max_recursion = max_recursion
      end

      def unique?
        @unique
      end

      # Alt filters swap out values for the result without calling the builder.
      # They are persistent through any depth
      def alts
        @alts ||= begin
          hsh = {}
          @request_filters.each do |f|
            next unless f["type"] == "alt"

            k = f["key"]
            v = f["value"]
            raise FilterError, "Invalid alt filter" if k.nil? || v.nil? || k.empty?

            hsh[k.to_s.downcase] << v
          end
        end
      end

      def run(count: 1)
        builder = fetch_builder(key)
        results = unique? ? {} : []
        attempts = max_attempts * count # max_attempts per result
        while results.size < count
          result = run_builder(builder, @request_filters, 0)
          if result
            if unique?
              results[result.text] = result
            else
              results << [result.text, result]
            end
          end

          attempts -= 1
          raise MaxAttemptsError if attempts.zero?
        end

        results.map { |_, v| v }
      end

      def fetch_builder(key)
        builder = store.find(key) || lookup.call(key)
        store.add(builder)
        builder
      end

      # A builder is hash with a key field, items, fitlers, and meta
      def run_builder(builder, filters, depth)
        depth += 1
        raise MaxRecursionError if depth > max_depth

        current_meta = request_meta + builder["meta"]
        return Result.new(text: alts[builder["key"]], type: :alt, meta: current_meta) if alts.key?(builder["key"])

        current_filters = filters + builder["filters"]
        current_items = filter_select(builder["items"], current_filters)
        current_items = filter_reject(current_items, current_filters)
        raise FilterError if current_items.empty?

        result = run_items(builder["strategy"], current_items, current_filters, depth)
        result.merge_meta(current_meta)
        result = apply_result_filters(result, item["filters"])
        return unless result

        apply_result_function(result, item["filters"])
      end

      def run_items(strategy, items, filters, depth)
        case strategy
        when "sequence"
          run_item_sequence(items, filters, depth)
        when "weighted"
          run_weighted_items(items, depth)
        else
          run_random_item(items, depth)
        end
      end

      def run_random_item(items, depth)
        run_item(items.sample, depth)
      end

      def run_item_sequence(items, filters, depth)
        results = items.map { |item| run_item(item, depth) }
        merge_results(results, filters, type: :sequence)
      end

      def merge_results(results, filters, type: :sequence)
        sep = Filter.separator(filters)
        result = Result.new(
          text: results.map(&:text).join(sep),
          type:,
          value: results.sum(&:value),
          multiplier: results.reduce(1) { |acc, r| acc * r.multiplier }
        )
        result.components += results
        result.merge_all_meta(results)
        result
      end

      def run_weighted_items(items, depth)
        total_weight = items.sum { |item| item.fetch("weight", 1).to_i }
        rand_weight = rand(total_weight)
        current_weight = 0
        item = items.find do |item|
          current_weight += item["weight"]
          current_weight > rand_weight
        end
        run_item(item, depth)
      end

      def run_item(item, depth)
        results = item["segments"].map { |seg| run_segment(seg, depth) }
        result = merge_results(results)
        result.merge_meta(item["meta"])
        result = apply_result_filters(result, item["filters"])
        return unless result

        apply_result_function(result, item["filters"])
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
          Result.new(text: seg["text"], value: seg["value"])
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
        run_builder(fetch_builder(seg["text"]), seg.fetch("filters", []), depth)
      end

      def apply_result_filters(result, filters)
        result
      end

      def apply_result_function(result, filters)
        result
      end

      def merge_meta(lhs, rhs)
        tmp = lhs.dup
        rhs.each do |k, v|
          v = v.is_a?(Array) ? v : Array(v)
          if tmp.key?(k)
            tmp[k] += v
          else
            tmp[k] = v
          end
        end
        tmp
      end

      def filter_select(items, filters)
        select_filters = filters.select { |f| f["type"] == "select" }
        return items if select_filters.empty?

        items.select do |item|
          select_filters.any? { |f| Filter.pass_select?(item["meta"], f["key"], f["value"]) }
        end
      end

      def filter_reject?(items, filters)
        reject_filters = filters.select { |f| f["type"] == "reject" }
        return items if reject_filters.empty?

        items.select do |item|
          reject_filters.all? { |f| Filter.pass_reject?(item["meta"], f["key"], f["value"]) }
        end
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
            request_filters: hash.fetch("request_filters", []),
            request_meta: hash.fetch("request_meta", {})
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
