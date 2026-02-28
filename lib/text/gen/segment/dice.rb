# frozen_string_literal: true

module Text
  module Gen
    module Segment
      class Dice
        DICE_MATCHER = /\[\s*(\d*[dD]\d+(?:\s*[+x\^~`-]\s*\d+)?)\s*\]/
        class << self
          def scan(scanner)
            str = scanner.scan(DICE_MATCHER)
            return unless str

            {
              "type" => "dice",
              "text" => scanner[1],
              "match" => str
            }
          end
        end
      end
    end
  end
end
