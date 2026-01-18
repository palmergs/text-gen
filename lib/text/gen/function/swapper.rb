# frozen_string_literal: true

module Text
  module Gen
    module Function
      class Swapper
        class << self
          def swap(str, key, val)
            return str if key.nil? || key.empty?

            puts("str=#{str} key=#{key} val=#{val}")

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
            case str
            when "1"
              "one"
            when "2"
              "two"
            when "3"
              "three"
            when "4"
              "four"
            when "5"
              "five"
            when "6"
              "six"
            when "7"
              "seven"
            when "8"
              "eight"
            when "9"
              "nine"
            else
              str
            end
          end
        end
      end
    end
  end
end
