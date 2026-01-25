# frozen_string_literal: true

module Text
  module Gen
    module Function
      class Downcase
        class << self
          def apply(result, _filter)
            text = result.text.downcase
            Result.from(text:, type: :function, result:)
          end
        end
      end
    end
  end
end
