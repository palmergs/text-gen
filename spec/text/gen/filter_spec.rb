# frozen_string_literal: true

RSpec.describe Text::Gen::Filter do
  let(:result) { Text::Gen::Result.new(text: "hello world", type: :test) }

  describe ".functions" do
    it "returns the result unchanged when filters are empty" do
      expect(described_class.functions(result, [])).to eq(result)
    end

    it "applies capitalize filter" do
      filters = [{ "type" => "capitalize" }]
      output = described_class.functions(result, filters)
      expect(output.text).to eq("Hello world")
    end

    it "applies downcase filter" do
      result = Text::Gen::Result.new(text: "HELLO WORLD", type: :test)
      filters = [{ "type" => "downcase" }]
      output = described_class.functions(result, filters)
      expect(output.text).to eq("hello world")
    end

    it "applies upcase filter" do
      filters = [{ "type" => "upcase" }]
      output = described_class.functions(result, filters)
      expect(output.text).to eq("HELLO WORLD")
    end

    it "applies titleize filter" do
      filters = [{ "type" => "titleize" }]
      output = described_class.functions(result, filters)
      expect(output.text).to eq("Hello World")
    end

    it "applies titleize filter and skips common words" do
      result = Text::Gen::Result.new(text: "the lord of the rings", type: :test)
      filters = [{ "type" => "titleize" }]
      output = described_class.functions(result, filters)
      expect(output.text).to eq("The Lord of the Rings")
    end

    it "applies meta filter" do
      filters = [{ "type" => "meta", "key" => "category", "value" => "test" }]
      output = described_class.functions(result, filters)
      expect(output.meta["category"]).to include("test")
    end

    it "applies meta filter with _text_ to capture rendered text" do
      filters = [{ "type" => "meta", "key" => "name", "value" => "_text_" }]
      output = described_class.functions(result, filters)
      expect(output.meta["name"]).to include("hello world")
    end

    it "applies meta filter with _value_ to capture result value" do
      result_with_value = Text::Gen::Result.new(text: "test", type: :test, value: 42)
      filters = [{ "type" => "meta", "key" => "score", "value" => "_value_" }]
      output = described_class.functions(result_with_value, filters)
      expect(output.meta["score"]).to include("42")
    end

    it "applies meta filter with _multiplier_ to capture result multiplier" do
      result_with_mult = Text::Gen::Result.new(text: "test", type: :test, multiplier: 3)
      filters = [{ "type" => "meta", "key" => "mult", "value" => "_multiplier_" }]
      output = described_class.functions(result_with_mult, filters)
      expect(output.meta["mult"]).to include("3")
    end

    it "applies meta filter with _length_ to capture text length" do
      filters = [{ "type" => "meta", "key" => "len", "value" => "_length_" }]
      output = described_class.functions(result, filters)
      expect(output.meta["len"]).to include("11")
    end

    it "applies censor filter and blocks matching text" do
      # Create a lookup that returns a builder with badwords
      lookup = lambda do |key|
        if key == "badwords"
          {
            "key" => "badwords",
            "items" => [
              { "segments" => [{ "type" => "constant", "text" => "hello world" }], "meta" => {} }
            ],
            "meta" => {},
            "filters" => []
          }
        end
      end

      filters = [{ "type" => "censor", "key" => "badwords" }]
      output = described_class.functions(result, filters, lookup: lookup)
      expect(output).to be_nil
    end

    it "applies censor filter and allows non-matching text" do
      lookup = lambda do |key|
        if key == "badwords"
          {
            "key" => "badwords",
            "items" => [
              { "segments" => [{ "type" => "constant", "text" => "badword" }], "meta" => {} }
            ],
            "meta" => {},
            "filters" => []
          }
        end
      end

      filters = [{ "type" => "censor", "key" => "badwords" }]
      output = described_class.functions(result, filters, lookup: lookup)
      expect(output).to eq(result)
    end

    it "applies censor filter with downcase function" do
      result_mixed = Text::Gen::Result.new(text: "Hello World", type: :test)
      lookup = lambda do |key|
        if key == "badwords"
          {
            "key" => "badwords",
            "items" => [
              { "segments" => [{ "type" => "constant", "text" => "hello world" }], "meta" => {} }
            ],
            "meta" => {},
            "filters" => []
          }
        end
      end

      filters = [{ "type" => "censor", "key" => "badwords", "value" => "downcase" }]
      output = described_class.functions(result_mixed, filters, lookup: lookup)
      expect(output).to be_nil
    end

    it "applies clear filter" do
      result.merge_kv("tag", "value1")
      result.merge_kv("tag", "value2")
      filters = [{ "type" => "clear", "key" => "tag", "value" => "value1" }]
      output = described_class.functions(result, filters)
      expect(output.meta["tag"]).to eq(["value2"])
    end

    it "applies multiple filters in sequence" do
      filters = [
        { "type" => "upcase" },
        { "type" => "meta", "key" => "processed", "value" => "true" }
      ]
      output = described_class.functions(result, filters)
      expect(output.text).to eq("HELLO WORLD")
      expect(output.meta["processed"]).to include("true")
    end
  end

  describe ".filter_select" do
    let(:items) do
      [
        { "text" => "item1", "meta" => { "tag" => ["a"] } },
        { "text" => "item2", "meta" => { "tag" => ["b"] } },
        { "text" => "item3", "meta" => { "tag" => %w[a b] } }
      ]
    end

    it "returns all items when no select filters" do
      expect(described_class.filter_select(items, [])).to eq(items)
    end

    it "filters items by meta key and value" do
      filters = [{ "type" => "select", "key" => "tag", "value" => "a" }]
      result = described_class.filter_select(items, filters)
      expect(result.length).to eq(2)
      expect(result.map { |i| i["text"] }).to contain_exactly("item1", "item3")
    end

    it "handles multiple select filters with OR logic" do
      filters = [
        { "type" => "select", "key" => "tag", "value" => "a" },
        { "type" => "select", "key" => "tag", "value" => "b" }
      ]
      result = described_class.filter_select(items, filters)
      expect(result.length).to eq(3)
    end
  end

  describe ".filter_reject" do
    let(:items) do
      [
        { "text" => "item1", "meta" => { "tag" => ["a"] } },
        { "text" => "item2", "meta" => { "tag" => ["b"] } },
        { "text" => "item3", "meta" => { "tag" => %w[a b] } }
      ]
    end

    it "returns all items when no reject filters" do
      expect(described_class.filter_reject(items, [])).to eq(items)
    end

    it "rejects items by meta key and value" do
      filters = [{ "type" => "reject", "key" => "tag", "value" => "a" }]
      result = described_class.filter_reject(items, filters)
      expect(result.length).to eq(1)
      expect(result.first["text"]).to eq("item2")
    end

    it "handles multiple reject filters with AND logic" do
      filters = [
        { "type" => "reject", "key" => "tag", "value" => "a" },
        { "type" => "reject", "key" => "tag", "value" => "b" }
      ]
      result = described_class.filter_reject(items, filters)
      expect(result.length).to eq(0)
    end
  end

  describe ".result_select" do
    it "returns result when no match filters" do
      expect(described_class.result_select(result, [])).to eq(result)
    end

    it "returns result when meta matches filter" do
      result.merge_kv("type", "test")
      filters = [{ "type" => "match", "key" => "type", "value" => "test" }]
      expect(described_class.result_select(result, filters)).to eq(result)
    end
  end

  describe ".result_reject" do
    it "returns result when no exclude filters" do
      expect(described_class.result_reject(result, [])).to eq(result)
    end

    it "returns result when meta does not match exclude filter" do
      result.merge_kv("type", "other")
      filters = [{ "type" => "exclude", "key" => "type", "value" => "test" }]
      expect(described_class.result_reject(result, filters)).to eq(result)
    end
  end

  describe ".filter_locale" do
    let(:items) do
      [
        { "segments" => [{ "type" => "constant", "text" => "cat" }], "meta" => { "en" => ["Hello"], "es" => ["Hola", "Buenos días"] } },
        { "segments" => [{ "type" => "constant", "text" => "dog" }], "meta" => {} }
      ]
    end

    it "returns items unchanged when no locale filter" do
      expect(described_class.filter_locale(items, [])).to eq(items)
    end

    it "replaces item text with locale value" do
      filters = [{ "type" => "locale", "key" => "en" }]
      result = described_class.filter_locale(items, filters)
      expect(result.first["segments"].first["text"]).to eq("Hello")
    end

    it "samples from multiple locale values" do
      filters = [{ "type" => "locale", "key" => "es" }]
      result = described_class.filter_locale(items, filters)
      expect(["Hola", "Buenos días"]).to include(result.first["segments"].first["text"])
    end

    it "keeps original item when no locale match" do
      filters = [{ "type" => "locale", "key" => "fr" }]
      result = described_class.filter_locale(items, filters)
      expect(result.first["segments"].first["text"]).to eq("cat")
    end

    it "keeps items with no meta unchanged" do
      filters = [{ "type" => "locale", "key" => "en" }]
      result = described_class.filter_locale(items, filters)
      expect(result.last["segments"].first["text"]).to eq("dog")
    end
  end

  describe ".separator" do
    it "returns empty string when no separator filter" do
      expect(described_class.separator([])).to eq("")
    end

    it "returns custom string when key is 'string'" do
      filters = [{ "type" => "separator", "key" => "string", "value" => ", " }]
      expect(described_class.separator(filters)).to eq(", ")
    end

    it "returns tab when key is 'tab'" do
      filters = [{ "type" => "separator", "key" => "tab" }]
      expect(described_class.separator(filters)).to eq("\t")
    end

    it "returns space when key is 'space'" do
      filters = [{ "type" => "separator", "key" => "space" }]
      expect(described_class.separator(filters)).to eq(" ")
    end

    it "returns newline when key is 'newline'" do
      filters = [{ "type" => "separator", "key" => "newline" }]
      expect(described_class.separator(filters)).to eq("\n")
    end

    it "returns empty string for unknown key" do
      filters = [{ "type" => "separator", "key" => "unknown" }]
      expect(described_class.separator(filters)).to eq("")
    end
  end

  describe ".filter_by_type" do
    let(:filters) do
      [
        { "type" => "capitalize" },
        { "type" => "meta", "key" => "tag" },
        { "type" => "upcase" }
      ]
    end

    it "returns the first filter matching type" do
      result = described_class.filter_by_type(filters, "meta")
      expect(result).to eq({ "type" => "meta", "key" => "tag" })
    end
  end

  describe ".filters_by_type" do
    let(:filters) do
      [
        { "type" => "select", "key" => "a" },
        { "type" => "meta", "key" => "tag" },
        { "type" => "select", "key" => "b" }
      ]
    end

    it "returns filters unchanged when filters are empty" do
      expect(described_class.filters_by_type([], "select")).to eq([])
    end

    it "returns all filters matching type" do
      result = described_class.filters_by_type(filters, "select")
      expect(result.length).to eq(2)
      expect(result).to contain_exactly(
        { "type" => "select", "key" => "a" },
        { "type" => "select", "key" => "b" }
      )
    end

    it "returns empty array when no filters match type" do
      result = described_class.filters_by_type(filters, "missing")
      expect(result).to eq([])
    end
  end

  describe ".constant_builder" do
    it "creates a builder with multiple segments parsed from a string" do
      # Create a builder with a string containing constant text and references
      builder = described_class.constant_builder("greeting", "Hello [name], welcome to [place]!")

      # Verify the builder structure
      expect(builder["key"]).to eq("greeting")
      expect(builder["items"].length).to eq(1)

      # Verify segments were parsed correctly (should have 5 segments total)
      segments = builder["items"][0]["segments"]
      expect(segments.length).to eq(5)

      # Check segment types
      expect(segments[0]["type"]).to eq("constant")
      expect(segments[0]["text"]).to eq("Hello ")

      expect(segments[1]["type"]).to eq("reference")
      expect(segments[1]["text"]).to eq("name")

      expect(segments[2]["type"]).to eq("constant")
      expect(segments[2]["text"]).to eq(", welcome to ")

      expect(segments[3]["type"]).to eq("reference")
      expect(segments[3]["text"]).to eq("place")

      expect(segments[4]["type"]).to eq("constant")
      expect(segments[4]["text"]).to eq("!")
    end

    it "can be used with runner to generate results from multiple segments" do
      # Set up a lookup that provides builders for referenced keys
      lookup = lambda do |key|
        case key
        when "name"
          {
            "key" => "name",
            "items" => [{ "segments" => [{ "type" => "constant", "text" => "Alice" }], "meta" => {} }],
            "meta" => {},
            "filters" => []
          }
        when "place"
          {
            "key" => "place",
            "items" => [{ "segments" => [{ "type" => "constant", "text" => "Wonderland" }], "meta" => {} }],
            "meta" => {},
            "filters" => []
          }
        end
      end

      # Create a runner and add the constant builder to its store
      runner = Text::Gen::Runner.new(key: "greeting", lookup: lookup)
      builder = described_class.constant_builder("greeting", "Hello [name], welcome to [place]!")
      runner.store.add("greeting", builder)

      # Run the builder and verify it resolves all segments
      results = runner.run(count: 1)
      expect(results.length).to eq(1)
      expect(results[0].text).to eq("Hello Alice, welcome to Wonderland!")
    end
  end
end
