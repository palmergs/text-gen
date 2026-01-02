# frozen_string_literal: true

require_relative "constant"
require_relative "dice"
require_relative "number"
require_relative "reference"

module Text
  module Gen
    module Segment
      class Parser
        class SegmentParseError < StandardError; end
        class << self
          def parse(str)
            segments = []
            scanner = StringScanner.new(str)
            until scanner.eos?
              seg = Dice.scan(scanner) || Reference.scan(scanner) || Number.scan(scanner) || Constant.scan(scanner)
              raise SegmentParseError, "Invalid segment: #{scanner.rest}" unless seg

              segments << seg
            end
            segments
          end
        end
      end
    end
  end
end
