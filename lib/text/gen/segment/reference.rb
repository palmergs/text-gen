# frozen_string_literal: true

module Text
  module Gen
    module Segment
      class Reference
        REFERENCE_MATCHER = /\[\s*([a-z0-9-]+(?::[a-z0-9i]+)*)\s*\]/
        class << self
          def scan(scanner)
            str = scanner.scan(REFERENCE_MATCHER)
            return unless str

            {
              "type" => "reference",
              "text" => scanner[1],
              "filters" => [],
              "meta" => {}
            }
          end
        end
      end
    end
  end
end
