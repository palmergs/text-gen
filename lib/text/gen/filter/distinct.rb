# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Return nil if the text value has already been generated
      class Distinct < Base
        def result(context, result)
          previous = context.remembered(key)
          return nil if previous.any? { |r| r.text == result.text }

          result
        end
      end
    end
  end
end
