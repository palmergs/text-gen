# frozen_string_literal: true

RSpec.describe Text::Gen::Runner do
  describe "item" do
    let(:lookup) { ->(key) { puts(key) } }
    let(:runner) { Text::Gen::Runner.new(key: "test", lookup:) }
    let(:item) do
      {
        "segments" => [
          {
            "text" => "cat",
            "type" => "constant"
          }
        ],
        "meta" => {}
      }
    end
    it "can generate result without a locale" do
      result = runner.run_item(item, 0)
      expect(result.text).to eq("cat")
      expect(result.value).to eq(0)
      expect(result.multiplier).to eq(1)
    end

    it "can generate a result with a locale" do
      runner.locale = "klingon"
      item["meta"]["klingon"] = ["vIghro'"]
      result = runner.run_item(item, 0)
      expect(result.text).to eq("vIghro'")
      expect(result.value).to eq(0)
      expect(result.multiplier).to eq(1)
    end
  end
end
