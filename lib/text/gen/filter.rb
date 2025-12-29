module Text
  module Gen
    class Filter
      class << self
        def pass_select?(meta, key, value)
          return true if value == "*" && meta.key?(key)
          return true if key == "*" && meta.values.any? { |arr| arr.include?(value) }

          meta[key]&.include?(value)
        end

        def pass_reject?(meta, key, value)
          return false if value == "*" && meta.key?(key)
          return false if key == "*" && meta.values.any? { |arr| arr.include?(value) }

          !meta[key]&.include?(value)
        end

        def separator(filters)
          filter = filters.find { |filter| filter["type"] == "separator" }
          return "" unless filter
          return filter["value"] if filter["key"] == "string"

          case filter["key"]
          when "tab"
            "\t"
          when "space"
            " "
          when "newline"
            "\n"
          else
            ""
          end
        end
      end
    end
  end
end
