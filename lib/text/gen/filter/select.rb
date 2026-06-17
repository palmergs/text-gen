# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Select reduces the items in the array to **only** those with passing
      # metadata. This happens before generation as opposed to `match` which
      # applies a pass/fail to the result.
      class Select < Base
        def items(_context, items)
          items.select do |item|
            pass_select?(item["meta"])
          end
        end

        private

        def pass_select?(meta)
          return true if value == "*" && meta.key?(key)
          return true if key == "*" && meta.values.any? { |arr| arr.include?(value) }

          meta[key]&.include?(value)
        end
      end
    end
  end
end
