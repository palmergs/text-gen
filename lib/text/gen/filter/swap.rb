# frozen_string_literal: true

module Text
  module Gen
    module Filter
      class Swap < Base
        DIGIT_WORDS = {
          "1" => "one", "2" => "two", "3" => "three",
          "4" => "four", "5" => "five", "6" => "six",
          "7" => "seven", "8" => "eight", "9" => "nine"
        }.freeze

        def result(context, result)
          return result if @depth && context.depth != @depth

          text = result.text
          text = swap(text, key, value)
          return result if text == result.text

          Result.from(result, text:, type: component_key)
        end

        private

        def swap(str, key, val)
          return str if key.nil? || key.empty?

          arr = str.split(/\s+/)
          arr = arr.map do |s|
            case key
            when "_digit_"
              swap_digit(s)
            when "_digit_without_one_"
              if s == "1"
                nil
              else
                swap_digit(s)
              end
            else
              swap_any(s, key, val.to_s)
            end
          end.compact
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
