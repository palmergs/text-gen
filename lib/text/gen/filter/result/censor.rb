# frozen_string_literal: true

require_relative "../result_filter"

module Text
  module Gen
    module Filter
      module Result
        class Censor < ResultFilter
          def apply(result)
            return result if lookup.nil? || key.nil?

            # Get the censor builder
            builder = lookup.call(key)
            return result unless builder

            # Create a runner to evaluate each item
            runner = Text::Gen::Runner.new(key: key, lookup: lookup)

            # Run each item in the builder once
            censor_texts = builder["items"].map do |item|
              item_result = runner.send(:run_item, key, item, 0)
              apply_function(item_result.text) if item_result
            end.compact.uniq

            # Get the text to compare
            compare_text = apply_function(result.text)

            # Check if result text matches any censor text
            return nil if censor_texts.include?(compare_text)

            result
          end

          private

          def apply_function(text)
            return text if value.nil? || value.empty?

            case value
            when "downcase"
              text.downcase
            when "upcase"
              text.upcase
            when "capitalize"
              text.capitalize
            else
              text
            end
          end
        end
      end
    end
  end
end
