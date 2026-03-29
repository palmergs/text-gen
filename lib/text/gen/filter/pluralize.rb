# frozen_string_literal: true

module Text
  module Gen
    module Filter
      class Pluralize < Base
        EXCEPTIONS = {
          "foot" => "feet",
          "axis" => "axes",
          "child" => "children",
          "codex" => "codices",
          "die" => "dice",
          "dwarf" => "dwarves",
          "goose" => "geese",
          "elf" => "elves",
          "man" => "men",
          "ox" => "oxen",
          "cactus" => "cacti",
          "thesis" => "theses",
          "criterion" => "criteria",
          "thief" => "thieves",
          "tooth" => "teeth",
          "wolf" => "wolves",
          "woman" => "women"
        }.freeze

        SINGLE = Set.new(%w[a an the this his her its my your our that their])

        def result(context, result)
          return result if @depth && context.depth != @depth

          text = result.text
          text = pluralize(text, result.multiplier)
          return result if text == result.text

          Result.from(result, text:, type: component_key)
        end

        private

        def pluralize(str, multiplier = 1)
          return str if str.empty?

          arr = str.split(/\s+/)
          return str if arr.length < 2

          idx = arr.rindex { |s| to_num(s) }

          # Use the multiplier if available, otherwise parse from text
          num = if multiplier > 1
                  multiplier
                else
                  (idx ? to_num(arr[idx]) : nil)
                end

          return str if num.nil? || num <= 1
          return str if idx && idx >= arr.length - 1

          dc = arr[-1].downcase
          arr[-1] = exceptions(dc) || single_letter(dc) || others(dc) || ends_with_y(dc) || simple(dc)
          arr.join(" ")
        end

        def to_num(str)
          return 1 if SINGLE.include?(str.downcase)

          str =~ /\d+/ ? str.to_i : nil
        end

        def exceptions(str)
          EXCEPTIONS[str]
        end

        def single_letter(str)
          return unless str =~ /^[a-zA-Z0-9]$/

          "#{str}'s"
        end

        def others(str)
          if str.end_with?("s") || str.end_with?("x") || str.end_with?("z") || str.end_with?("ch") || str.end_with?("sh")
            "#{str}es"
          end
        end

        def ends_with_y(str)
          "#{str[0..-2]}ies" if str.end_with?("y")
        end

        def simple(str)
          "#{str}s"
        end
      end
    end
  end
end
