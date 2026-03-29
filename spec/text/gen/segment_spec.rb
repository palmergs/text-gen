# frozen_string_literal: true

RSpec.describe Text::Gen::Runner do
  let(:lookup) { ->(key) { puts(key) } }
  let(:runner) { Text::Gen::Runner.new(key: "test", lookup:) }
  describe "dice" do
    it "can generate a result from dice notation" do
      result = runner.run_segment(Text::Gen::Context.new(store: nil), {
                                    "type" => "dice",
                                    "text" => "4d4"
                                  })
      expect(result.multiplier).to be > 4
    end
  end

  describe "constant" do
    it "can generate a result from text" do
      result = runner.run_segment(Text::Gen::Context.new(store: nil), {
                                    "type" => "constant",
                                    "text" => "constant text"
                                  })
      expect(result.multiplier).to eq(1)
      expect(result.value).to eq(0)
    end
  end
end
