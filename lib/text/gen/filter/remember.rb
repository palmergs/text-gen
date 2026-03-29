# frozen_string_literal: true

module Text
  module Gen
    module Filter
      class Remember
        def result(context, result)
          previous = context.remembered(key)
          return previous.sample unless previous.nil? || previous.empty?

          result
        end
      end
    end
  end
end
