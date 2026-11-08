# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Store do
  let(:context) { nil }

  def make_filter(key:, value:, depth: nil)
    described_class.new({ "type" => "store", "key" => key, "value" => value }, depth)
  end

  def make_result(text, type: :test, components: [])
    Text::Gen::Result.new(text:, type:).tap { |r| r.components.append(*components) }
  end

  describe "#result" do
    it "stores the text of the matching component in meta under the value key" do
      filter = make_filter(key: "nation-name", value: "short-name")
      name = make_result("Boring", type: "nation-name")
      result = make_result("The Kingdom of Boring", type: "nation", components: [name])
      result = filter.result(context, result)
      expect(result.meta["short-name"]).to include("Boring")
    end

    it "matches the result itself when its type is the key" do
      filter = make_filter(key: "nation-name", value: "short-name")
      result = filter.result(context, make_result("Boring", type: "nation-name"))
      expect(result.meta["short-name"]).to include("Boring")
    end

    it "finds components nested deeper in the historic stack" do
      filter = make_filter(key: "nation-name", value: "short-name")
      name = make_result("Boring", type: "nation-name", components: [make_result("Boring", type: :constant)])
      wrapped = make_result("Boring", type: "fn(titleize)", components: [name])
      result = make_result("The Boring Empire", type: "nation", components: [wrapped])
      result = filter.result(context, result)
      expect(result.meta["short-name"]).to include("Boring")
    end

    it "matches a component type ignoring its category prefix" do
      filter = make_filter(key: "nation-name", value: "short-name")
      name = make_result("Boring", type: "world>nation-name")
      result = make_result("The Kingdom of Boring", type: "nation", components: [name])
      result = filter.result(context, result)
      expect(result.meta["short-name"]).to include("Boring")
    end

    it "matches the full category-prefixed key" do
      filter = make_filter(key: "world>nation-name", value: "short-name")
      name = make_result("Boring", type: "world>nation-name")
      result = make_result("The Kingdom of Boring", type: "nation", components: [name])
      result = filter.result(context, result)
      expect(result.meta["short-name"]).to include("Boring")
    end

    it "appends to existing meta values for the key" do
      filter = make_filter(key: "nation-name", value: "short-name")
      name = make_result("Boring", type: "nation-name")
      original = make_result("The Kingdom of Boring", type: "nation", components: [name])
      original.merge_kv("short-name", "Oldname")
      result = filter.result(context, original)
      expect(result.meta["short-name"]).to contain_exactly("Oldname", "Boring")
    end

    it "returns the same result when no component matches the key" do
      filter = make_filter(key: "nation-name", value: "short-name")
      original = make_result("The Kingdom of Boring", type: "nation",
                                                      components: [make_result("Kingdom", type: "nation-type")])
      result = filter.result(context, original)
      expect(result).to be(original)
    end

    it "returns the same result when the meta value is already stored" do
      filter = make_filter(key: "nation-name", value: "short-name")
      name = make_result("Boring", type: "nation-name")
      original = make_result("The Kingdom of Boring", type: "nation", components: [name])
      original.merge_kv("short-name", "Boring")
      result = filter.result(context, original)
      expect(result).to be(original)
    end

    it "returns the same result when key or value is missing" do
      filter = described_class.new({ "type" => "store" }, nil)
      original = make_result("Boring", type: "nation-name")
      expect(filter.result(context, original)).to be(original)
    end

    it "returns a new Result with component_key type when meta changes" do
      filter = make_filter(key: "nation-name", value: "short-name")
      name = make_result("Boring", type: "nation-name")
      original = make_result("The Kingdom of Boring", type: "nation", components: [name])
      result = filter.result(context, original)
      expect(result).not_to be(original)
      expect(result.type).to eq("fn(store:nation-name:short-name)")
      expect(result.text).to eq("The Kingdom of Boring")
    end

    it "returns the result unchanged when the depth does not match the context depth" do
      filter = make_filter(key: "nation-name", value: "short-name", depth: 2)
      ctx = instance_double(Text::Gen::Context, depth: 1)
      name = make_result("Boring", type: "nation-name")
      original = make_result("The Kingdom of Boring", type: "nation", components: [name])
      expect(filter.result(ctx, original)).to be(original)
    end
  end

  describe "integration with the runner" do
    def build_item(segments, meta: {})
      { "segments" => Text::Gen::Segment::Parser.parse(segments), "meta" => meta, "filters" => [] }
    end

    def build_builder(items:, meta: {}, filters: [])
      { "items" => items, "meta" => meta, "filters" => filters }
    end

    let(:lookup) do
      lambda { |key|
        case key
        when "nation"
          build_builder(
            items: [build_item("The [nation-type] of [nation-name]"), build_item("The [nation-name] [nation-type]")],
            filters: [{ "type" => "store", "key" => "nation-name", "value" => "short-name" }]
          ).merge("key" => "nation")
        when "nation-type"
          build_builder(items: %w[Kingdom Empire].map { |t| build_item(t) }).merge("key" => "nation-type")
        when "nation-name"
          build_builder(items: %w[Boring Xanadu].map { |t| build_item(t) }).merge("key" => "nation-name")
        end
      }
    end

    it "stores the generated nation name in the result meta" do
      runner = Text::Gen::Runner.new(key: "nation", lookup:)
      results = runner.run(count: 20)
      results.each do |r|
        name = r.meta["short-name"]&.first
        expect(name).not_to be_nil
        expect(r.text).to include(name)
      end
      expect(results.map { |r| r.meta["short-name"].first }.uniq.sort).to eq(%w[Boring Xanadu])
    end

    it "makes the stored value available to a match filter on a later reference" do
      lookup_with_match = lambda { |key|
        builder = lookup.call(key)
        builder["items"] = [build_item("The [nation-type] of [nation-name]")] if key == "nation"
        builder
      }
      runner = Text::Gen::Runner.new(
        key: "nation",
        lookup: lookup_with_match,
        filters: [{ "type" => "match", "key" => "short-name", "value" => "*" }]
      )
      result = runner.run.first
      expect(result.meta["short-name"]).to contain_exactly("Boring").or contain_exactly("Xanadu")
    end
  end
end
