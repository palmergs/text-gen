# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Downcase returns the result text using the default lowercase rules
      class Downcase < Base
        def result(context, result)
          return result if @depth && context.depth != @depth

          text = result.text
          text = text.downcase
          return result if text == result.text

          Result.from(result, text:, type: component_key)
        end
      end
    end
  end
end
