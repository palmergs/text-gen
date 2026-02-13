# frozen_string_literal: true

require_relative "../result_filter"

module Text
  module Gen
    module Filter
      module Result
        class Clear < ResultFilter
          def apply(result)
            transform_with_meta(result) do |new_result|
              new_result.clear_meta(key, value)
            end
          end
        end
      end
    end
  end
end
