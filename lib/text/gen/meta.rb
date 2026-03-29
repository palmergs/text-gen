# frozen_string_literal: true

module Text
  module Gen
    class Meta
      class << self
        def merge_meta(lhs, rhs)
          return {} unless lhs && rhs
          return lhs.dup if rhs.empty?
          return rhs.dup if lhs.empty?

          hsh = {}
          lhs.each { |k, v| append_kv(hsh, k, v) }
          rhs.each { |k, v| append_kv(hsh, k, v) }
          hsh
        end

        def append_kv(hsh, key, val)
          key = key.to_s.downcase
          arr = val.is_a?(Array) ? val : Array(val)
          hsh[key] = hsh.key?(key) ? (hsh[key] + arr).uniq : arr.dup
          hsh
        end

        def clear_kv(hsh, key, val)
          if key == "*" && val == "*"
            hsh.clear
          elsif key == "*"
            hsh.each_value { |arr| arr.delete(val) }
          elsif val == "*"
            hsh.delete(key)
          else
            hsh[key]&.delete(val)
          end
          hsh
        end
      end
    end
  end
end
