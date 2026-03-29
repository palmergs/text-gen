# frozen_string_literal: true

RSpec.describe Text::Gen::Filter do
  let(:result) { Text::Gen::Result.new(text: "hello world", type: :test) }
  let(:result2) { Text::Gen::Result.new(text: "hello world, John", type: :test) }

end
