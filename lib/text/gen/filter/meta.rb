# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Meta adds meta tags to the result
      class Meta < Base
        def result(context, result)
          return result if @depth && context.depth != @depth

          new_meta = Text::Gen::Meta.append_kv(result.meta.dup, key, meta_value(result))
          return result if new_meta == result.meta

          Result.from(result, type: component_key, meta: new_meta)
        end

        def meta_value(result)
          case value
          when "_text_"
            result.text
          when "_value_"
            result.value.to_s
          when "_multiplier_"
            result.multiplier.to_s
          when "_words_"
            result.text.split(/\s+/).length.to_s
          when "_length_"
            result.text.length.to_s
          else
            value
          end
        end
      end
    end
  end
end
