# frozen_string_literal: true

module Text
  module Gen
    module Filter
      class Replace < Base
        def builder(_context, builder)
          return builder unless builder["key"] == key

          Result.new(text: value, type: "replace")
        end
      end
    end
  end
end
