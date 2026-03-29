# frozen_string_literal: true

module Text
  module Gen
    # ResultAccumulator handles accumulating results with attempt tracking
    class ResultAccumulator
      class << self
        def accumulate(count:, max_attempts:, &)
          new(count: count, max_attempts: max_attempts).accumulate(&)
        end
      end

      def initialize(count:, max_attempts:)
        @count = [count, 1].max
        @max_attempts = [max_attempts, 1].max
        @results = []
        @attempts = max_attempts * count
      end

      def accumulate(&block)
        while @results.size < @count
          result = block.call
          add_result(result) if result

          @attempts -= 1
          raise MaxAttemptsError if @attempts.zero?
        end

        @results
      end

      private

      def add_result(result)
        @results << result
      end
    end
  end
end
