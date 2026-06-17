# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Select do
  let(:context) { nil }

  def make_filter(key:, value:)
    described_class.new({ "type" => "select", "key" => key, "value" => value }, nil)
  end

  def make_item(meta = {})
    { "segments" => ["text"], "meta" => meta }
  end

  describe "#items" do
    it "keeps items whose meta contains the matching key-value" do
      filter = make_filter(key: "color", value: "red")
      items = [make_item({ "color" => ["red"] }), make_item({ "color" => ["blue"] })]
      result = filter.items(context, items)
      expect(result.length).to eq(1)
      expect(result.first["meta"]["color"]).to include("red")
    end

    it "removes items whose meta does not match" do
      filter = make_filter(key: "color", value: "red")
      items = [make_item({ "color" => ["blue"] }), make_item({})]
      expect(filter.items(context, items)).to be_empty
    end

    it "with value '*', keeps items that have the key regardless of value" do
      filter = make_filter(key: "color", value: "*")
      items = [make_item({ "color" => ["any"] }), make_item({})]
      result = filter.items(context, items)
      expect(result.length).to eq(1)
    end

    it "with key '*', keeps items that have the value in any meta array" do
      filter = make_filter(key: "*", value: "red")
      items = [make_item({ "shade" => ["red"] }), make_item({ "shade" => ["blue"] })]
      result = filter.items(context, items)
      expect(result.length).to eq(1)
    end

    it "returns all matching items from a mixed list" do
      filter = make_filter(key: "type", value: "sword")
      items = [
        make_item({ "type" => ["sword"] }),
        make_item({ "type" => ["axe"] }),
        make_item({ "type" => ["sword"] })
      ]
      expect(filter.items(context, items).length).to eq(2)
    end
  end
end
