# frozen_string_literal: true

require_relative "../result_filter"

module Text
  module Gen
    module Filter
      module Result
        class Meta < ResultFilter
          def apply(result)
            transform_with_meta(result) do |new_result|
              meta_value = case value
                           when "_text_"
                             result.text
                           when "_value_"
                             result.value.to_s
                           when "_multiplier_"
                             result.multiplier.to_s
                           when "_length_"
                             result.text.length.to_s
                           else
                             value
                           end
              new_result.merge_kv(key, meta_value)
            end
          end
        end
      end
    end
  end
end
