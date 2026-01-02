# frozen_string_literal: true

module Text
  module Gen
    module Segment
      class Number
        NUMBER_MATCHER = /([+-]?\d+)/
        class << self
          def scan(scanner)
            str = scanner.scan(NUMBER_MATCHER)
            return unless str

            {
              "type" => "constant",
              "text" => str,
              "value" => 0,
              "multiplier" => Integer(str)
            }
          end
        end
      end
    end
  end
end
