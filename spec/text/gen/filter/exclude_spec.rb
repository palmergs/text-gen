# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Exclude do
  let(:context) { nil }

  def make_filter(key:, value:)
    described_class.new({ "type" => "exclude", "key" => key, "value" => value }, nil)
  end

  def make_result(meta = {})
    result = Text::Gen::Result.new(text: "hello", type: :test)
    meta.each { |k, v| result.merge_kv(k, v) }
    result
  end

  describe "#result" do
    it "returns nil when meta key-value matches (excludes it)" do
      filter = make_filter(key: "color", value: "red")
      result = filter.result(context, make_result({ "color" => "red" }))
      expect(result).to be_nil
    end

    it "returns the result when meta does not match" do
      filter = make_filter(key: "color", value: "red")
      result = filter.result(context, make_result({ "color" => "blue" }))
      expect(result).not_to be_nil
    end

    it "returns the result when meta key is absent" do
      filter = make_filter(key: "color", value: "red")
      result = filter.result(context, make_result({}))
      expect(result).not_to be_nil
    end

    it "with value '*', returns nil when key exists regardless of value" do
      filter = make_filter(key: "color", value: "*")
      result = filter.result(context, make_result({ "color" => "anything" }))
      expect(result).to be_nil
    end

    it "with value '*', returns result when key does not exist" do
      filter = make_filter(key: "color", value: "*")
      result = filter.result(context, make_result({}))
      expect(result).not_to be_nil
    end

    it "with key '*', returns nil when value is found in any meta array" do
      filter = make_filter(key: "*", value: "red")
      result = filter.result(context, make_result({ "color" => "red" }))
      expect(result).to be_nil
    end

    it "with key '*', returns result when value is not found in any meta array" do
      filter = make_filter(key: "*", value: "red")
      result = filter.result(context, make_result({ "color" => "blue" }))
      expect(result).not_to be_nil
    end

    it "returns nil when given nil" do
      filter = make_filter(key: "color", value: "red")
      expect(filter.result(context, nil)).to be_nil
    end
  end
end
