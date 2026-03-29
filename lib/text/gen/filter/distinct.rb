# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Return nil if the text value has already been generated
      class Distinct < Base
        def result(context, result)
          return result if @depth && context.depth != @depth

          previous = context.remembered(key)
          return nil if previous.any? { |r| r.text.strip.downcase == result.text.strip.downcase }

          result
        end
      end
    end
  end
end
