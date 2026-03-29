# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Locale if the key on the filter matches a meta key, then
      # the value of the key becomes a replacement item
      #
      # For example if a filter with the type and key of  "locale:en"
      # were run against an item with segments of `["gracias"]` but with a meta value
      # of `{"en": ["thanks", "thank you"]}` then a new item would replace
      # the existing item with a randomly selected segment from the meta.
      class Locale < Base
        def items(_context, items)
          items.map { |item| locale_item(item) || item }
        end

        private

        def locale_item(item)
          meta = item["meta"]
          return if meta.nil? || meta.empty?

          locale_text = meta[key.downcase]&.sample
          return unless locale_text

          constant_item(locale_text, item)
        end

        def constant_item(text, item)
          segments = Segment::Parser.parse(text)
          citem = { "segments" => segments }
          if item
            citem["value"] = item["value"] if item["value"]
            citem["multiplier"] = item["multiplier"] if item["multiplier"]
            citem["filters"] = item["filters"] if item["filters"]
            citem["meta"] = item["meta"] if item["meta"]
          end
          citem
        end
      end
    end
  end
end
