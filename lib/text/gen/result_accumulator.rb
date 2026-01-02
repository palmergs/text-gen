# frozen_string_literal: true

module Text
  module Gen
    # ResultAccumulator handles accumulating results with attempt tracking
    class ResultAccumulator
      class << self
        def accumulate(unique:, count:, max_attempts:, &block)
          new(unique: unique, count: count, max_attempts: max_attempts).accumulate(&block)
        end
      end

      def initialize(unique:, count:, max_attempts:)
        @unique = unique
        @count = [count, 1].max
        @max_attempts = [max_attempts, 1].max
        @results = unique ? {} : []
        @attempts = max_attempts * count
      end

      def accumulate(&block)
        while @results.size < @count
          result = block.call
          add_result(result) if result

          @attempts -= 1
          raise MaxAttemptsError if @attempts.zero?
        end

        @results.map { |_, v| v }
      end

      private

      def add_result(result)
        if @unique
          @results[result.text] = result
        else
          @results << [result.text, result]
        end
      end
    end
  end
end
