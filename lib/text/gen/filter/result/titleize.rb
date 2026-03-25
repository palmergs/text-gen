# frozen_string_literal: true

require "set"
require_relative "../result_filter"

module Text
  module Gen
    module Filter
      module Result
        class Titleize < ResultFilter
          SKIP_WORDS = Set.new(%w[a an and as at but by for if in of on or the to v via vs])

          def apply(result)
            transform_text(result, titleize(result.text))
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
end
