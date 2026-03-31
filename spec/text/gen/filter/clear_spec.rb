# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Clear do
  let(:context) { nil }

  def make_filter(key:, value:)
    described_class.new({ "type" => "clear", "key" => key, "value" => value }, nil)
  end

  def make_result_with_meta(text, meta = {})
    result = Text::Gen::Result.new(text:, type: :test)
    meta.each { |k, v| result.merge_kv(k, v) }
    result
  end

  describe "#result" do
    it "removes a specific value from a meta key" do
      filter = make_filter(key: "color", value: "red")
      result = filter.result(context, make_result_with_meta("gem", { "color" => "red" }))
      expect(result.meta["color"]).not_to include("red")
    end

    it "clears all values for a key when value is '*'" do
      filter = make_filter(key: "color", value: "*")
      result = filter.result(context, make_result_with_meta("gem", { "color" => "red" }))
      expect(result.meta.key?("color")).to be false
    end

    it "clears a value from all keys when key is '*'" do
      filter = make_filter(key: "*", value: "red")
      original = make_result_with_meta("gem", { "color" => "red", "type" => "red" })
      result = filter.result(context, original)
      expect(result.meta["color"]).not_to include("red")
      expect(result.meta["type"]).not_to include("red")
    end

    it "clears all meta when key and value are both '*'" do
      filter = make_filter(key: "*", value: "*")
      original = make_result_with_meta("gem", { "color" => "red", "size" => "large" })
      result = filter.result(context, original)
      expect(result.meta).to be_empty
    end

    it "returns the same result when meta is unchanged" do
      filter = make_filter(key: "color", value: "red")
      original = make_result_with_meta("gem", { "color" => "blue" })
      result = filter.result(context, original)
      expect(result).to be(original)
    end

    it "returns a new Result with component_key type when meta changes" do
      filter = make_filter(key: "color", value: "red")
      original = make_result_with_meta("gem", { "color" => "red" })
      result = filter.result(context, original)
      expect(result).not_to be(original)
      expect(result.type).to eq("fn(clear:color:red)")
    end
  end
end
