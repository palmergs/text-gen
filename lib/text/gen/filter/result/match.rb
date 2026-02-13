# frozen_string_literal: true

require_relative "../result_filter"

module Text
  module Gen
    module Filter
      module Result
        class Match < ResultFilter
          def apply(result)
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
end
