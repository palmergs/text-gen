# frozen_string_literal: true

module Text
  module Gen
    # Result stores the generated text, value and metadata and context about
    # how it was created
    class Result
      attr_reader :text, :type, :key, :value, :multiplier, :meta, :component

      def initialize(text:, type:, value: 0, multiplier: 1)
        @text = text
        @type = type.to_s
        @value = [0, (value || 0).to_i].max
        @multiplier = [1, (multiplier || 1).to_i].max
        @meta = {}
        @components = []
      end

      def merge_all_meta(results)
        results.each do |r|
          r.meta.each { |k, v| merge_kv(k, v) }
        end
      end

      def merge_meta(hsh)
        hsh.each { |k, v| merge_kv(k, v) }
      end

      def merge_kv(key, val)
        key = key.to_s.downcase
        arr = val.is_a?(Array) ? val : Array(val)
        if meta.key?(key)
          meta[key] += arr
        else
          meta[key] = arr
        end
      end
    end
  end
end
