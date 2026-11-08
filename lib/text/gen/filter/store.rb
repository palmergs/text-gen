# frozen_string_literal: true

module Text
  module Gen
    module Filter
      # Store appends a meta value based on the current historic stack of the
      # result. The key names a component in the result's component tree (a
      # builder key such as `nation-name`, with or without a category prefix)
      # and the value is the meta key that the component's text is appended to.
      #
      # For example `store:nation-name:short-name` on a `nation` builder that
      # generates "The Kingdom of Boring" appends "Boring" to
      # `result.meta["short-name"]` so it can be referenced later with
      # `match`/`select` or read from the final result.
      class Store < Base
        def result(context, result)
          return result if @depth && context.depth != @depth
          return result if key.nil? || value.nil?

          component = find_component(result)
          return result if component.nil?

          new_meta = Text::Gen::Meta.append_kv(result.meta.dup, value, component.text)
          return result if new_meta == result.meta

          Result.from(result, type: component_key, meta: new_meta)
        end

        private

        # Depth-first search of the result and its components for the first
        # component whose type matches the key
        def find_component(result)
          return result if type_matches?(result.type)

          result.components.each do |component|
            found = find_component(component)
            return found if found
          end

          nil
        end

        def type_matches?(type)
          return false if type.nil?

          type == key || type.split(">").last == key
        end
      end
    end
  end
end
