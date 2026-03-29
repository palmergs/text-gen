# frozen_string_literal: true

module Text
  module Gen
    module Filter
      class Match < Base
        def result(_context, result)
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
