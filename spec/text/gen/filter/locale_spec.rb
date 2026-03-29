# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Locale do
  let(:context) { nil }

  def make_filter(key:)
    described_class.new({ "type" => "locale", "key" => key }, nil)
  end

  def make_item(segments:, meta: {})
    { "segments" => segments, "meta" => meta }
  end

  describe "#items" do
    it "replaces item segments with locale text when meta has a matching key" do
      filter = make_filter(key: "en")
      item = make_item(segments: ["gracias"], meta: { "en" => ["thanks"] })
      result = filter.items(context, [item])
      expect(result.length).to eq(1)
      # The replaced item has new segments parsed from the locale text
      expect(result.first["segments"]).not_to be_empty
    end

    it "leaves items unchanged when meta has no matching locale key" do
      filter = make_filter(key: "en")
      item = make_item(segments: ["gracias"], meta: { "es" => ["gracias"] })
      result = filter.items(context, [item])
      expect(result.first).to be(item)
    end

    it "leaves items unchanged when meta is empty" do
      filter = make_filter(key: "en")
      item = make_item(segments: ["hello"], meta: {})
      result = filter.items(context, [item])
      expect(result.first).to be(item)
    end

    it "preserves item value, multiplier, filters, and meta on the replaced item" do
      filter = make_filter(key: "en")
      item = make_item(
        segments: ["gracias"],
        meta: { "en" => ["thanks"], "type" => ["greeting"] }
      ).merge("value" => 5, "multiplier" => 2, "filters" => [{ "type" => "upcase" }])

      result = filter.items(context, [item])
      replaced = result.first
      expect(replaced["value"]).to eq(5)
      expect(replaced["multiplier"]).to eq(2)
      expect(replaced["filters"]).to eq([{ "type" => "upcase" }])
    end

    it "processes multiple items, replacing only those with a matching locale" do
      filter = make_filter(key: "en")
      item_with_locale = make_item(segments: ["gracias"], meta: { "en" => ["thanks"] })
      item_without_locale = make_item(segments: ["hello"], meta: {})

      result = filter.items(context, [item_with_locale, item_without_locale])
      expect(result.length).to eq(2)
      expect(result[1]).to be(item_without_locale)
    end
  end
end
