# frozen_string_literal: true

require_relative "base"

module Text
  module Gen
    module Filter
      # Base class for filters that operate on item arrays
      # Subclasses should implement #apply(items) -> Array
      class ItemFilter < Base
        def apply(items)
          raise NotImplementedError, "Subclasses must implement #apply(items)"
        end
      end
    end
  end
end
