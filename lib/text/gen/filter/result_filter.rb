# frozen_string_literal: true

require_relative "base"

module Text
  module Gen
    module Filter
      # Base class for filters that operate on Result objects
      # Subclasses should implement #apply(result) -> Result or nil
      class ResultFilter < Base
        def apply(result)
          raise NotImplementedError, "Subclasses must implement #apply(result)"
        end

        protected

        # Helper to create a new result preserving metadata
        def transform_text(result, new_text)
          Text::Gen::Result.from(text: new_text, type: component_key, result: result)
        end

        # Helper to create a new result and modify metadata
        def transform_with_meta(result, new_text = nil)
          new_result = Text::Gen::Result.from(
            text: new_text || result.text,
            type: component_key,
            result: result
          )
          yield new_result if block_given?
          new_result
        end
      end
    end
  end
end
