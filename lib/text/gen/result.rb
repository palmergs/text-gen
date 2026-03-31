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

      def filter?
        type.start_with?("fn(")
      end

      def filter_match?(component_key)
        return true if type == component_key
        return false unless filter?

        components.any? { |c| c.filter_match?(component_key) }
      end

      def merge_all_meta(results)
        (results || []).each { |r| @meta = Text::Gen::Meta.merge_meta(meta, r.meta) }
      end

      def merge_meta(hsh)
        @meta = Text::Gen::Meta.merge_meta(meta, hsh)
      end

      def merge_kv(key, val)
        Text::Gen::Meta.append_kv(meta, key, val)
      end

      def clear_meta(key, val)
        @meta = Text::Gen::Meta.clear_kv(meta, key, val)
      end

      def to_s
        @text
      end

      class << self
        def from(result, type:, text: nil, value: nil, multiplier: nil, meta: nil)
          text ||= result.text
          value ||= result.value
          multiplier ||= result.multiplier
          new(text:, type:, value:, multiplier:).tap do |s|
            s.components.append(result)
            s.merge_meta(meta || result.meta)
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
            multiplier: val.zero? ? mul : 1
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
