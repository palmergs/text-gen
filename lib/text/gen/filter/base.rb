# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Base class for all filters
      # Provides common utilities and template method pattern
      class Base
        attr_reader :filter, :lookup

        def initialize(filter = {}, lookup: nil)
          @filter = filter
          @lookup = lookup
        end

        # Template method - must be implemented by subclasses
        def apply(input)
          raise NotImplementedError, "Subclasses must implement #apply"
        end

        def component_key
          "function:#{ type }"
        end

        # Shared utilities
        def key
          filter["key"]
        end

        def value
          filter["value"]
        end

        def type
          filter["type"]
        end
      end
    end
  end
end
