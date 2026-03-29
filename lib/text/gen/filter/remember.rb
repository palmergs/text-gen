# frozen_string_literal: true

module Text
  module Gen
    module Filter
      class Remember < Base
        def result(context, result)
          return result if key != context.current_key

          previous = context.remembered(key)
          return previous.sample unless previous.nil? || previous.empty?

          result
        end
      end
    end
  end
end
