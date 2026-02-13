# frozen_string_literal: true

require_relative "../result_filter"

module Text
  module Gen
    module Filter
      module Result
        class Swap < ResultFilter
          DIGIT_WORDS = {
            "1" => "one", "2" => "two", "3" => "three",
            "4" => "four", "5" => "five", "6" => "six",
            "7" => "seven", "8" => "eight", "9" => "nine"
          }.freeze

          def apply(result)
            transform_text(result, swap(result.text, key, value))
          end

          private

          def swap(str, key, val)
            return str if key.nil? || key.empty?

            arr = str.split(/\s+/)
            arr = arr.map do |s|
              case key
              when "digit"
                swap_digit(s)
              else
                swap_any(s, key, val.to_s)
              end
            end
            arr.join(" ")
          end

          def swap_any(str, key, val)
            str == key ? val : str
          end

          def swap_digit(str)
            DIGIT_WORDS.fetch(str, str)
          end
        end
      end
    end
  end
end
