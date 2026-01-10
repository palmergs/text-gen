# frozen_string_literal: true

require_relative "gen/version"
require_relative "gen/filter_error"
require_relative "gen/lookup_error"
require_relative "gen/max_attempts_error"
require_relative "gen/max_recursion_error"

require_relative "gen/function/titleizer"
require_relative "gen/function/pluralizer"
require_relative "gen/function/swapper"
require_relative "gen/result_accumulator"
require_relative "gen/result"
require_relative "gen/segment/parser"
require_relative "gen/filter"
require_relative "gen/store"
require_relative "gen/runner"

module Text
  module Gen
    class Error < StandardError; end
    # Your code goes here...
  end
end
