# frozen_string_literal: true

require_relative "../result_filter"

module Text
  module Gen
    module Filter
      module Result
        class Upcase < ResultFilter
          def apply(result)
            transform_text(result, result.text.upcase)
          end
        end
      end
    end
  end
end
