# frozen_string_literal: true

module Text
  module Gen
    module Function
      class Capitalizer
        class << self
          def apply(result, _filter)
            text = result.text.capitalize
            Result.from(text:, type: :function, result:)
          end
        end
      end
    end
  end
end
