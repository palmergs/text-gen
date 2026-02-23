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

    it "locale filter on a reference segment applies to that builder's items" do
      first_name = {
        "items" => [
          { "segments" => [{ "type" => "constant", "text" => "Robert" }], "meta" => { "nickname" => ["Bob"] } },
          { "segments" => [{ "type" => "constant", "text" => "William" }], "meta" => { "nickname" => ["Bill"] } },
          { "segments" => [{ "type" => "constant", "text" => "John" }], "meta" => {} }
        ],
        "filters" => [],
        "meta" => {}
      }
      last_name = {
        "items" => [{ "segments" => [{ "type" => "constant", "text" => "Smith" }], "meta" => {} }],
        "filters" => [],
        "meta" => {}
      }
      full_name = {
        "items" => [
          {
            "segments" => [
              { "type" => "reference", "text" => "first-name", "filters" => [{ "type" => "locale", "key" => "nickname" }] },
              { "type" => "constant", "text" => " " },
              { "type" => "reference", "text" => "last-name", "filters" => [] }
            ],
            "meta" => {}
          }
        ],
        "filters" => [],
        "meta" => {}
      }

      name_runner = Text::Gen::Runner.new(
        key: "full-name",
        lookup: lambda { |key|
          case key
          when "first-name" then first_name
          when "last-name" then last_name
          when "full-name" then full_name
          end
        }
      )

      texts = name_runner.run(count: 30).map(&:text)
      # items with nickname metadata are replaced by the nickname
      expect(texts).to include("Bob Smith")
      expect(texts).to include("Bill Smith")
      # items without nickname metadata pass through unchanged
      expect(texts).to include("John Smith")
      # formal names are never used when a nickname is available
      expect(texts).not_to include("Robert Smith")
      expect(texts).not_to include("William Smith")
    end

    it "includes builder key and function type in components" do
      item["filters"] = [{ "type" => "capitalize" }]
      result = runner.run_item("test_key", item, 0)
      expect(result.type).to eq("function:capitalize")
      expect(result.components.first.type).to eq("test_key")
    end
  end
end
