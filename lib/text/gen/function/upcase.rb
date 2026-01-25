# frozen_string_literal: true

module Text
  module Gen
    module Function
      class Upcase
        class << self
          def apply(result, _filter)
            text = result.text.upcase
            Result.from(text:, type: :function, result:)
          end
        end
      end
    end
  end
end
