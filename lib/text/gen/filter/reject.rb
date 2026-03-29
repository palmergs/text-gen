# frozen_string_literal: true

module Text
  module Gen
    module Filter
      class Reject < Base
        def items(_context, items)
          items.select do |item|
            pass_reject?(item["meta"])
          end
        end

        private

        def pass_reject?(meta)
          return false if value == "*" && meta.key?(key)
          return false if key == "*" && meta.values.any? { |arr| arr.include?(value) }

          !meta[key]&.include?(value)
        end
      end
    end
  end
end
