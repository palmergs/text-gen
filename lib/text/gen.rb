# frozen_string_literal: true

require_relative "gen/version"

require_relative "gen/result_accumulator"
require_relative "gen/result"
require_relative "gen/segment/parser"
require_relative "gen/filter"
require_relative "gen/store"
require_relative "gen/runner"

module Text
  module Gen
    class MaxRecursionError < StandardError; end
    class MaxAttemptsError < StandardError; end
    class NoItemMatched < StandardError; end
    class FilterError < StandardError; end
    class LookupError < StandardError; end
  end
end
