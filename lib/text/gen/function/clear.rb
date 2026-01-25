# frozen_string_literal: true

module Text
  module Gen
    module Function
      class Clear
        class << self
          def apply(result, filter)
            new_result = Result.from(text: result.text, type: :function, result:)
            new_result.clear_meta(filter["key"], filter["value"])
            new_result
          end
        end
      end
    end
  end
end
