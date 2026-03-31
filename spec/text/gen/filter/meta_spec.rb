# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Meta do
  let(:context) { nil }

  def make_filter(key:, value:)
    described_class.new({ "type" => "meta", "key" => key, "value" => value }, nil)
  end

  def make_result(text, value: 0, multiplier: 1)
    Text::Gen::Result.new(text:, type: :test, value:, multiplier:)
  end

  describe "#result" do
    it "appends a static value to result meta" do
      filter = make_filter(key: "color", value: "red")
      result = filter.result(context, make_result("ruby"))
      expect(result.meta["color"]).to include("red")
    end

    it "appends _text_ as the result text" do
      filter = make_filter(key: "name", value: "_text_")
      result = filter.result(context, make_result("Aragorn"))
      expect(result.meta["name"]).to include("Aragorn")
    end

    it "appends _value_ as the result value string" do
      filter = make_filter(key: "gold", value: "_value_")
      result = filter.result(context, make_result("coins", value: 42))
      expect(result.meta["gold"]).to include("42")
    end

    it "appends _multiplier_ as the result multiplier string" do
      filter = make_filter(key: "qty", value: "_multiplier_")
      result = filter.result(context, make_result("arrows", multiplier: 3))
      expect(result.meta["qty"]).to include("3")
    end

    it "appends _words_ as the word count of the result text" do
      filter = make_filter(key: "wc", value: "_words_")
      result = filter.result(context, make_result("the great sword"))
      expect(result.meta["wc"]).to include("3")
    end

    it "appends _length_ as the character count of the result text" do
      filter = make_filter(key: "len", value: "_length_")
      result = filter.result(context, make_result("hello"))
      expect(result.meta["len"]).to include("5")
    end

    it "returns the same result when meta is unchanged" do
      filter = make_filter(key: "color", value: "red")
      original = make_result("ruby")
      original.merge_kv("color", "red")
      result = filter.result(context, original)
      expect(result).to be(original)
    end

    it "returns a new Result with component_key type when meta changes" do
      filter = make_filter(key: "color", value: "red")
      original = make_result("ruby")
      result = filter.result(context, original)
      expect(result).not_to be(original)
      expect(result.type).to eq("fn(meta:color:red)")
    end
  end
end
