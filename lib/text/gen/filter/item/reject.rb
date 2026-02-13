# frozen_string_literal: true

require_relative "../item_filter"

module Text
  module Gen
    module Filter
      module Item
        class Reject < ItemFilter
          def apply(items)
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
end
