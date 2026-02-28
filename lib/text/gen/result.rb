# frozen_string_literal: true

module Text
  module Gen
    # Result stores the generated text, value and metadata and context about
    # how it was created
    class Result
      SEPARATORS = { "tab" => "\t", "newline" => "\n", "space" => " " }.freeze

      attr_reader :text, :type, :value, :multiplier, :meta, :components

      def initialize(text:, type:, value: 0, multiplier: 1)
        @text = text
        @type = type.to_s
        @value = [0, (value || 0).to_i].max
        @multiplier = [1, (multiplier || 1).to_i].max
        @meta = {}
        @components = []
      end

      def to_h
        {
          text:,
          type:,
          value:,
          multiplier:,
          meta:,
          components: components.map(&:to_h)
        }
      end

      def merge_all_meta(results)
        return unless results

        results.each do |r|
          r.meta.each { |k, v| merge_kv(k, v) }
        end
      end

      def merge_meta(hsh)
        return unless hsh

        hsh.each { |k, v| merge_kv(k, v) }
      end

      def merge_kv(key, val)
        key = key.to_s.downcase
        arr = val.is_a?(Array) ? val : Array(val)
        meta[key] = meta.key?(key) ? (meta[key] + arr).uniq : arr.dup
      end

      def clear_meta(key, val)
        if key == "*" && val == "*"
          @meta = {}
        elsif key == "*"
          @meta.each_value { |v| v.delete(val) }
        elsif val == "*"
          @meta.delete(key)
        else
          @meta[key]&.delete(val)
        end
      end

      def to_s
        @text
      end

      class << self
        def from(text:, type:, result:, value: nil, multiplier: nil)
          value ||= result.value
          multiplier ||= result.multiplier
          new(text:, type:, value:, multiplier:).tap do |s|
            s.components.append(result)
            s.merge_meta(result.meta)
          end
        end

        def merge(results, value: nil, multiplier: nil, separator: "", meta: {}, type: :sequence)
          results = results.compact
          mul = multiplier || results.reduce(1) { |acc, r| acc * r.multiplier }
          val = value || results.sum(&:value)
          sep = SEPARATORS[separator] || separator
          new(
            text: results.map(&:text).join(sep),
            type: type,
            value: val * mul,
            multiplier: 1
          ).tap do |s|
            s.components.append(*results)
            s.merge_all_meta(results)
            s.merge_meta(meta)
          end
        end
      end
    end
  end
end
