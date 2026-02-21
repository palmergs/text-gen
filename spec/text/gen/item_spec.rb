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
      result = runner.run_item("key", item, 0)
      expect(result.text).to eq("cat")
      expect(result.value).to eq(0)
      expect(result.multiplier).to eq(1)
    end

    it "can generate a result with a locale" do
      item["meta"]["klingon"] = ["vIghro'"]
      builder = { "items" => [item], "meta" => {}, "filters" => [] }
      klingon_runner = Text::Gen::Runner.new(
        key: "test",
        lookup: ->(key) { builder if key == "test" },
        request_filters: [{ "type" => "locale", "key" => "klingon" }]
      )
      result = klingon_runner.run.first
      expect(result.text).to eq("vIghro'")
      expect(result.value).to eq(0)
      expect(result.multiplier).to eq(1)
    end

    it "child builder locale filter applies only to that builder's items" do
      dish = {
        "items" => [
          { "segments" => [{ "type" => "constant", "text" => "pasta" }], "meta" => { "es" => ["fideos"] } },
          { "segments" => [{ "type" => "constant", "text" => "salad" }], "meta" => { "es" => ["ensalada"] } }
        ],
        "filters" => [{ "type" => "locale", "key" => "es" }],
        "meta" => {}
      }
      menu = {
        "items" => [
          { "segments" => [{ "type" => "reference", "text" => "dish" }], "meta" => { "es" => ["menú"] } }
        ],
        "filters" => [],
        "meta" => {}
      }
      menu_runner = Text::Gen::Runner.new(
        key: "menu",
        lookup: ->(key) { key == "dish" ? dish : menu }
      )
      results = menu_runner.run(count: 10)
      # dish items should be translated via the child builder's locale filter
      expect(results.map(&:text)).to all(satisfy { |t| %w[fideos ensalada].include?(t) })
      # the menu item itself is not translated (no locale filter on runner or menu builder)
      expect(results.map(&:text)).not_to include("menú")
    end

    it "includes builder key and function type in components" do
      item["filters"] = [{ "type" => "capitalize" }]
      result = runner.run_item("test_key", item, 0)
      expect(result.type).to eq("function:capitalize")
      expect(result.components.first.type).to eq("test_key")
    end
  end
end
