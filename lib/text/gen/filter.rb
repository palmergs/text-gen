# frozen_string_literal: true

require_relative "filter/base"
require_relative "filter/result_filter"
require_relative "filter/item_filter"

# Result filters
require_relative "filter/result/capitalize"
require_relative "filter/result/censor"
require_relative "filter/result/clear"
require_relative "filter/result/downcase"
require_relative "filter/result/exclude"
require_relative "filter/result/match"
require_relative "filter/result/meta"
require_relative "filter/result/pluralize"
require_relative "filter/result/swap"
require_relative "filter/result/titleize"
require_relative "filter/result/upcase"

# Item filters
require_relative "filter/item/select"
require_relative "filter/item/reject"

module Text
  module Gen
    module Filter
      SEPARATORS = { "tab" => "\t", "newline" => "\n", "space" => " " }.freeze

      RESULT_FILTER_CLASSES = {
        "capitalize" => Filter::Result::Capitalize,
        "censor" => Filter::Result::Censor,
        "clear" => Filter::Result::Clear,
        "downcase" => Filter::Result::Downcase,
        "exclude" => Filter::Result::Exclude,
        "match" => Filter::Result::Match,
        "meta" => Filter::Result::Meta,
        "pluralize" => Filter::Result::Pluralize,
        "swap" => Filter::Result::Swap,
        "titleize" => Filter::Result::Titleize,
        "upcase" => Filter::Result::Upcase
      }.freeze

      ITEM_FILTER_CLASSES = {
        "select" => Filter::Item::Select,
        "reject" => Filter::Item::Reject
      }.freeze

      class << self
        def functions(result, filters, lookup: nil)
          return result if filters.nil? || filters.empty?

          filters.each do |filter|
            filter_class = RESULT_FILTER_CLASSES[filter["type"]]
            if filter_class
              filter_instance = filter_class.new(filter, lookup: lookup)
              result = filter_instance.apply(result)
            end
          end

          result
        end

        def filter_select(items, filters)
          select_filters = filters_by_type(filters, "select")
          return items if select_filters.empty?

          # OR logic: any filter matches
          items.select do |item|
            select_filters.any? do |filter|
              filter_instance = ITEM_FILTER_CLASSES["select"].new(filter)
              filter_instance.apply([item]).any?
            end
          end
        end

        def filter_reject(items, filters)
          reject_filters = filters_by_type(filters, "reject")
          return items if reject_filters.empty?

          # AND logic: all filters must pass
          reject_filters.each do |filter|
            filter_instance = ITEM_FILTER_CLASSES["reject"].new(filter)
            items = filter_instance.apply(items)
          end
          items
        end

        def result_select(result, filters)
          match_filters = filters_by_type(filters, "match")
          return result if match_filters.empty?

          # OR logic: any filter matches
          match_filters.any? do |filter|
            filter_instance = RESULT_FILTER_CLASSES["match"].new(filter)
            filter_instance.apply(result)
          end ? result : nil
        end

        def result_reject(result, filters)
          exclude_filters = filters_by_type(filters, "exclude")
          return result if exclude_filters.empty?

          # AND logic: all filters must pass
          exclude_filters.all? do |filter|
            filter_instance = RESULT_FILTER_CLASSES["exclude"].new(filter)
            filter_instance.apply(result)
          end ? result : nil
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

        # Returns a hash of all available filters with their parameters
        # Filters that require explicit parameters will have an array of parameter names
        # Filters that don't require parameters will have an empty array
        def available_filters
          result_filters = RESULT_FILTER_CLASSES.keys.each_with_object({}) do |name, hash|
            hash[name] = filter_parameters(name)
          end

          item_filters = ITEM_FILTER_CLASSES.keys.each_with_object({}) do |name, hash|
            hash[name] = filter_parameters(name)
          end

          result_filters.merge(item_filters)
        end

        private

        # Define which filters require explicit parameters
        FILTERS_WITH_PARAMETERS = {
          "swap" => ["key", "value"],
          "meta" => ["key", "value"],
          "censor" => ["key", "value"],
          "match" => ["key", "value"],
          "exclude" => ["key", "value"],
          "select" => ["key", "value"],
          "reject" => ["key", "value"]
        }.freeze

        def filter_parameters(filter_name)
          FILTERS_WITH_PARAMETERS.fetch(filter_name, [])
        end
      end
    end
  end
end
