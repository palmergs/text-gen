# frozen_string_literal: true

module Text
  module Gen
    module Function
      class Meta
        class << self
          def apply(result, filter)
            new_result = Result.from(text: result.text, type: :function, result:)
            new_result.merge_kv(filter["key"], filter["value"])
            new_result
          end
        end
      end
    end
  end
end
