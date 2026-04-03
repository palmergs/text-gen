# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Base class for all filters
      # Provides common utilities and template method pattern
      class Base
        def initialize(filter, depth)
          @filter = filter
          @depth = depth
        end

        def component_key
          "fn(#{to_s})"
        end

        # Shared utilities
        def key
          return @key if defined?(@key)

          @key = @filter["key"].nil? || @filter["key"].empty? ? nil : @filter["key"]
        end

        def value
          return @value if defined?(@value)

          @value = @filter["value"].nil? || @filter["value"].empty? ? nil : @filter["value"]
        end

        def type
          @type ||= @filter["type"]
        end

        def to_s
          return "#{ type }:#{ key }:#{ value }" if value
          return "#{ type }:#{ key }" if key
          type
        end

        class << self
          def filter_name
            @filter_name ||= name.split("::").last
          end

          def filter_key
            filter_name.downcase
          end
        end
      end
    end
  end
end
