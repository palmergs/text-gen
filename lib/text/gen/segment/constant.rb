# frozen_string_literal: true

module Text
  module Gen
    module Segment
      class Constant
        TEXT = /(?:(?:\\\[)|(?:\\\])|[^\[\]\d])+/
        class << self
          def scan(scanner)
            str = scanner.scan(TEXT)
            return unless str

            {
              "type" => "constant",
              "text" => str,
              "match" => str,
            }
          end
        end
      end
    end
  end
end
