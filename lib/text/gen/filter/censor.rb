# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Censor looks up a different builder and rejects the result if
      # the result text is included in the
      class Censor < Base
        def result(context, result)
          return result if @depth && context.depth != @depth

          return result if key.nil?

          builder = context.store.fetch(key)
          return result unless builder

          # Build a list of censor texts
          runner = Text::Gen::Runner.new(key:, lookup: nil)
          censor = Context.new(context.store)
          list = builder["items"].map do |item|
            runner.run_item(censor, item)&.text
          end.compact.uniq

          # Get the text to compare
          compare_text = apply_function(result.text)

          # Return nil if result text matches any censor text
          return if list.any? { |s| apply_function(s) == compare_text }

          result
        end

        private

        def apply_function(text)
          return nil unless text

          # default is case insensitve comparison
          return text.downcase if value.nil? || value.empty?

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
