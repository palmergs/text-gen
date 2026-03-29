# frozen_string_literal: true

require_relative "filter/base"
Dir[File.join(__dir__, "filter", "*.rb")].each { |f| require f unless f.end_with?("/base.rb") }

module Text
  module Gen
    module Filter
      class << self
        def available_filters
          Base.subclasses
        end

        def build(hsh_or_key, depth)
          hsh = hsh_or_key.is_a?(Hash) ? hsh_or_key : key_to_hsh(hsh_or_key)
          filter_class = available_filters.find { |f| f.filter_name == hsh["type"] }
          filter_class.new(hsh, depth) if filter_class
        end

        def key_to_hsh(key)
          type, key, value = key.split(":", 3)
          { "type" => type, "text" => key, "value" => value }
        end
      end
    end
  end
end
