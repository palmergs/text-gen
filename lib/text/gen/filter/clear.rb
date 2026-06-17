# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Clear removes result meta
      class Clear < Base
        def result(context, result)
          return result if @depth && context.depth != @depth

          new_meta = Text::Gen::Meta.clear_kv(result.meta, key, value)
          return result if new_meta == result.meta

          Result.from(result, type: component_key, meta: new_meta)
        end
      end
    end
  end
end
