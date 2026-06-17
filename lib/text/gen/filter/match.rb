# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Match returns `nil` unless the result metadata includes
      # the given pattern.
      class Match < Base
        def result(context, result)
          return result if @depth && context.depth != @depth
          return nil if result.nil?
          return result if value == "*" && result.meta.key?(key)
          return result if key == "*" && result.meta.values.any? { |arr| arr.include?(value) }
          return result if result.meta[key]&.include?(value)

          nil
        end
      end
    end
  end
end
