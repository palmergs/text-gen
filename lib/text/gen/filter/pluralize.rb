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
          text = if key && value
                   substitute(text, result.multiplier)
                 elsif key
                   pluralize_by_key(text, result.multiplier, result)
                 else
                   pluralize(text, result.multiplier)
                 end
          return result if text == result.text

          Result.from(result, text:, type: component_key)
        end

        private

        # Splits a string into alternating word and non-word tokens, preserving all characters.
        # e.g. "5 swords." => ["5", " ", "swords", "."]
        def tokenize(str)
          str.scan(/\w+|\W+/)
        end

        def pluralize_by_key(str, multiplier, result)
          tokens = tokenize(str)
          word_tokens = tokens.grep(/\w/)
          idx = word_tokens.rindex { |s| to_num(s) }
          num = if multiplier > 1
                  multiplier
                else
                  (idx ? to_num(word_tokens[idx]) : nil)
                end
          return str if num.nil? || num <= 1

          component = find_component(result, key)
          return str unless component

          component_text = component.text
          return str if component_text.nil? || component_text.strip.empty?

          component_tokens = tokenize(component_text)
          last_word_idx = component_tokens.rindex { |t| t.match?(/\w/) }
          return str unless last_word_idx

          dc = component_tokens[last_word_idx].downcase
          component_tokens[last_word_idx] =
            exceptions(dc) || single_letter(dc) || others(dc) || ends_with_y(dc) || simple(dc)
          str.sub(component_text, component_tokens.join)
        end

        def find_component(result, search_key)
          return result if result.type == search_key

          result.components.each do |c|
            found = find_component(c, search_key)
            return found if found
          end
          nil
        end

        def substitute(str, multiplier = 1)
          tokens = tokenize(str)
          word_tokens = tokens.grep(/\w/)
          idx = word_tokens.rindex { |s| to_num(s) }
          num = if multiplier > 1
                  multiplier
                else
                  (idx ? to_num(word_tokens[idx]) : nil)
                end
          return str if num.nil? || num <= 1

          tokens.map! { |t| t.match?(/\A#{Regexp.escape(key)}\z/i) ? value : t }
          tokens.join
        end

        def pluralize(str, multiplier = 1)
          return str if str.empty?

          tokens = tokenize(str)
          word_tokens = tokens.grep(/\w/)
          return str if word_tokens.length < 2

          idx = word_tokens.rindex { |s| to_num(s) }

          # Use the multiplier if available, otherwise parse from text
          num = if multiplier > 1
                  multiplier
                else
                  (idx ? to_num(word_tokens[idx]) : nil)
                end

          return str if num.nil? || num <= 1
          return str if idx && idx >= word_tokens.length - 1

          last_word_idx = tokens.rindex { |t| t.match?(/\w/) }
          dc = tokens[last_word_idx].downcase
          tokens[last_word_idx] = exceptions(dc) || single_letter(dc) || others(dc) || ends_with_y(dc) || simple(dc)
          tokens.join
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
