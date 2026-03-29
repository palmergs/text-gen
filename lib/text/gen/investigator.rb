# frozen_string_literal: true

module Text
  module Gen
    class Investigator
      attr_reader :key, :lookup, :max_recursion

      def initialize(key:, lookup:, max_recursion: 10)
        @store = Store.new(lookup)
        @key = key.to_s.downcase
        @max_recursion = max_recursion
      end

      def investigate
        visit_and_recurse(key, 0).sort.uniq
      end

      def visit_and_recurse(key, depth)
        depth += 1
        raise MaxRecursionError if depth > max_recursion

        builder = store.fetch(key)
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
      rescue StandardError
        [key]
      end
    end
  end
end
