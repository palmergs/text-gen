# frozen_string_literal: true

require_relative "../item_filter"

module Text
  module Gen
    module Filter
      module Item
        class Locale < ItemFilter
          def apply(items)
            items.map { |item| locale_item(item) || item }
          end

          private

          def locale_item(item)
            meta = item["meta"]
            return if meta.nil? || meta.empty?

            locale_text = meta[key.downcase]&.sample
            return unless locale_text

            Filter.constant_item(locale_text, item)
          end
        end
      end
    end
  end
end
