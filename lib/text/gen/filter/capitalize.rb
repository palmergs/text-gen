# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Capitalize the result text; first character only by default.
      # Use `capitalize:force` to use the default ruby `capitalize` method
      class Capitalize < Base
        def result(context, result)
          return result if @depth && context.depth != @depth

          text = result.text
          text = key == "force" ? text.capitalize : text.sub(/\S/, &:upcase)
          return result if text == result.text

          Result.from(result, text:, type: component_key)
        end
      end
    end
  end
end
