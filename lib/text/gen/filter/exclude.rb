# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Exclude is the opposite of `match` and returns nil if
      # the result metadata is matches the pattern in this filter.
      class Exclude < Base
        def result(context, result)
          return result if @depth && context.depth != @depth
          return if result.nil?
          return if value == "*" && result.meta.key?(key)
          return if key == "*" && result.meta.values.any? { |arr| arr.include?(value) }
          return if result.meta[key]&.include?(value)

          result
        end
      end
    end
  end
end
