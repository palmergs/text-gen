# frozen_string_literal: true

module Text
  module Gen
    module Filter
      class Upcase < Base
        def result(_context, result)
          text = result.text
          text = text.upcase
          return result if text == result.text

          Result.from(result, text:, type: component_key)
        end
      end
    end
  end
end
