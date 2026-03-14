# frozen_string_literal: true

require_relative "../result_filter"

module Text
  module Gen
    module Filter
      module Result
        class Capitalize < ResultFilter
          def apply(result)
            if key == "sentence"
              transform_text(result, result.text.sub(/\S/, &:upcase))
            else
              transform_text(result, result.text.capitalize)
            end
          end
        end
      end
    end
  end
end
