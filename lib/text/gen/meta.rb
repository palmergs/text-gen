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
          return {} if key == "*" && val == "*"

          new_hsh = {}
          if key == "*"
            hsh.each_key { |k| new_hsh[k] = hsh[k].dup.reject { |v| v == val } }
          elsif val == "*"
            hsh.each_key { |k| new_hsh[k] = hsh[k].dup unless k == key }
          else
            hsh.each_key do |k|
              if hsh.key?(k)
                new_hsh[k] = k == key ? hsh[k].reject { |v| v == val } : hsh[k].dup
              end
            end
          end

          new_hsh
        end
      end
    end
  end
end
