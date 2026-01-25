# frozen_string_literal: true

module Text
  module Gen
    module Function
      class Titleizer
        SKIP_WORDS = Set.new(%w[a an and as at but by for if in of on or the to v via vs])

        class << self
          def apply(result, _filter)
            text = titleize(result.text)
            Result.from(text:, type: :function, result:)
          end

          def titleize(str)
            str.split(/\s+/).map.with_index do |word, idx|
              idx.zero? || !SKIP_WORDS.include?(word) ? word.capitalize : word
            end.join(" ")
          end
        end
      end
    end
  end
end
