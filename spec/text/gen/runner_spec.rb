# frozen_string_literal: true

RSpec.describe Text::Gen::Runner do
  it "can be instantiated" do
    lookup = ->(key) { puts(key) }
    runner = Text::Gen::Runner.new(key: "key", lookup:)
    expect(runner).to be_a(Text::Gen::Runner)
  end
end
