# frozen_string_literal: true

module Text
  module Gen
    module Filter
      class Select < Base
        def apply(items)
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
