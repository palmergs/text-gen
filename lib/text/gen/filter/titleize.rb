# frozen_string_literal: true

module Text
  module Gen
    module Filter
      class Titleize < Base
        SKIP_WORDS = Set.new(%w[a an and as at but by for if in of on or the to v via vs])

        def result(context, result)
          return result if @depth && context.depth != @depth

          text = result.text
          text = titleize(text)
          return result if text == result.text

          Result.from(result, text:, type: component_key)
        end

        private

        def titleize(str)
          str.split(/\s+/).map.with_index do |word, idx|
            idx.zero? || !SKIP_WORDS.include?(word) ? word.sub(/\S/, &:upcase) : word
          end.join(" ")
        end
      end
    end
  end
end
