# frozen_string_literal: true

RSpec.describe Text::Gen::Runner do
  it "can be instantiated" do
    lookup = ->(key) { puts(key) }
    runner = Text::Gen::Runner.new(key: "key", lookup:)
    expect(runner).to be_a(Text::Gen::Runner)
  end

  describe "#error_result" do
    let(:lookup) { ->(_key) {} }
    let(:runner) { Text::Gen::Runner.new(key: "test", lookup:) }

    it "creates a result with custom error text" do
      result = runner.error_result("custom error message")

      expect(result).to be_a(Text::Gen::Result)
      expect(result.text).to eq("custom error message")
      expect(result.type).to eq("error")
    end

    it "creates a result with default error text when no argument given" do
      result = runner.error_result

      expect(result).to be_a(Text::Gen::Result)
      expect(result.text).to eq("{error}")
      expect(result.type).to eq("error")
    end

    it "returns error result when builder is not found" do
      results = runner.run(count: 1)

      expect(results.length).to eq(1)
      expect(results.first.text).to eq("{builder `test` not found}")
      expect(results.first.type).to eq("error")
    end
  end
end
