# frozen_string_literal: true

require_relative "../result_filter"

module Text
  module Gen
    module Filter
      module Result
        class Exclude < ResultFilter
          def apply(result)
            return nil if result.nil?
            return nil if value == "*" && result.meta.key?(key)
            return nil if key == "*" && result.meta.values.any? { |arr| arr.include?(value) }
            return nil if result.meta[key]&.include?(value)

            result
          end
        end
      end
    end
  end
end
