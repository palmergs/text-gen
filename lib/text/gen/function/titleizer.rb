# frozen_string_literal: true

module Text
  module Gen
    module Function
      class Titleizer
        SKIP_WORDS = Set.new(%w[a an and as at but by for if in of on or the to v via vs])

        class << self
          def titleize(str)
            arr = str.split(/\s+/)
            idx = 0
            len = arr.length
            while idx < len
              arr[idx] = arr[idx].capitalize if idx.zero? || !SKIP_WORDS.include?(arr[idx])
              idx += 1
            end
            arr.join(" ")
          end
        end
      end
    end
  end
end
