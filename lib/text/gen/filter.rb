# frozen_string_literal: true

require_relative "function/capitalizer"
require_relative "function/clear"
require_relative "function/downcase"
require_relative "function/meta"
require_relative "function/pluralizer"
require_relative "function/swapper"
require_relative "function/titleizer"
require_relative "function/upcase"

module Text
  module Gen
    class Filter
      SEPARATORS = { "tab" => "\t", "newline" => "\n", "space" => " " }.freeze

      FUNCTION_CLASSES = {
        "capitalize" => Function::Capitalizer,
        "clear" => Function::Clear,
        "downcase" => Function::Downcase,
        "meta" => Function::Meta,
        "pluralize" => Function::Pluralizer,
        "swap" => Function::Swapper,
        "titleize" => Function::Titleizer,
        "upcase" => Function::Upcase
      }.freeze

      class << self
        def functions(result, filters)
          return result if filters.nil? || filters.empty?

          filters.each do |filter|
            function_class = FUNCTION_CLASSES[filter["type"]]
            result = function_class.apply(result, filter) if function_class
          end

          result
        end

        def filter_select(items, filters)
          select_filters = filters_by_type(filters, "select")
          return items if select_filters.empty?

          items.select do |item|
            select_filters.any? { |f| pass_select?(item["meta"], f["key"], f["value"]) }
          end
        end

        def filter_reject(items, filters)
          reject_filters = filters_by_type(filters, "reject")
          return items if reject_filters.empty?

          items.select do |item|
            reject_filters.all? { |f| pass_reject?(item["meta"], f["key"], f["value"]) }
          end
        end

        def result_select(result, filters)
          match_filters = filters_by_type(filters, "match")
          return result if match_filters.empty?
          return result if match_filters.any? { |f| pass_select?(result.meta, f["key"], f["value"]) }

          nil
        end

        def result_reject(result, filters)
          exclude_filters = filters_by_type(filters, "exclude")
          return result if exclude_filters.empty?
          return result if exclude_filters.all? { |f| pass_reject?(result.meta, f["key"], f["value"]) }

          nil
        end

        # Create a builder that always returns a constant value
        def constant_builder(key, str)
          {
            "key" => key,
            "items" => [constant_item(str)],
            "meta" => {},
            "filters" => []
          }
        end

        def constant_item(str, item = nil)
          segments = Segment::Parser.parse(str)
          citem = { "segments" => segments }
          if item
            citem["value"] = item["value"] if item["value"]
            citem["multiplier"] = item["multiplier"] if item["multiplier"]
            citem["filters"] = item["filters"] if item["filters"]
            citem["meta"] = item["meta"] if item["meta"]
          end
          citem
        end

        # Replace locale is used on an item; if the item is selected and has
        # associated meta value of "locale" and the request is using that locale value
        # then replace the item text with the value of the meta. If there is
        # more than one value, select at random.
        # Returns a new item with locale text and preserved value/multiplier, or nil
        def replace_locale(item, locale)
          return if locale.nil?
          return if item.nil?

          meta = item["meta"]
          return if meta.nil? || meta.empty?

          locale_text = meta[locale.downcase]&.sample
          return unless locale_text

          constant_item(locale_text, item)
        end

        def pass_select?(meta, key, value)
          return true if value == "*" && meta.key?(key)
          return true if key == "*" && meta.values.any? { |arr| arr.include?(value) }

          meta[key]&.include?(value)
        end

        def pass_reject?(meta, key, value)
          return false if value == "*" && meta.key?(key)
          return false if key == "*" && meta.values.any? { |arr| arr.include?(value) }

          !meta[key]&.include?(value)
        end

        def separator(filters)
          return "" unless filters

          separator_filter = filter_by_type(filters, "separator")
          return "" unless separator_filter
          return separator_filter["value"] if separator_filter["key"] == "string"

          SEPARATORS.fetch(separator_filter["key"], "")
        end

        def filter_by_type(filters, type)
          filters&.find { |f| f["type"] == type }
        end

        def filters_by_type(filters, type)
          return [] if filters.nil? || filters.empty?

          filters.select { |f| f["type"] == type }
        end
      end
    end
  end
end
