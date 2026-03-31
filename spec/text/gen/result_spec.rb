# frozen_string_literal: true

RSpec.describe Text::Gen::Result do
  describe "#filter?" do
    it "returns true when type starts with fn(" do
      result = Text::Gen::Result.new(text: "hello", type: "fn(pluralize)")
      expect(result.filter?).to be true
    end

    it "returns false for non-filter types" do
      expect(Text::Gen::Result.new(text: "hello", type: :constant).filter?).to be false
      expect(Text::Gen::Result.new(text: "hello", type: "my-builder").filter?).to be false
    end
  end

  describe "#filter_match?" do
    it "returns true when the result type exactly matches the component key" do
      result = Text::Gen::Result.new(text: "Hello", type: "fn(capitalize)")
      expect(result.filter_match?("fn(capitalize)")).to be true
    end

    it "returns false for a non-filter result" do
      result = Text::Gen::Result.new(text: "hello", type: "my-builder")
      expect(result.filter_match?("fn(capitalize)")).to be false
    end

    it "returns false when the filter key doesn't match" do
      result = Text::Gen::Result.new(text: "HELLO", type: "fn(upcase)")
      expect(result.filter_match?("fn(capitalize)")).to be false
    end

    it "matches through a chain of filter components" do
      inner = Text::Gen::Result.new(text: "Hello", type: "fn(capitalize)")
      outer = Text::Gen::Result.from(inner, text: "HELLO", type: "fn(upcase)")
      expect(outer.filter_match?("fn(capitalize)")).to be true
    end

    it "returns false when the key is absent from the component chain" do
      inner = Text::Gen::Result.new(text: "Hello", type: "fn(capitalize)")
      outer = Text::Gen::Result.from(inner, text: "HELLO", type: "fn(upcase)")
      expect(outer.filter_match?("fn(pluralize)")).to be false
    end
  end

  describe "meta" do
    it "can clear meta data" do
      result = Text::Gen::Result.new(text: "test", type: :test)
      result.merge_kv("alpha", "one")
      result.merge_kv("alpha", "two")
      result.merge_kv("alpha", "three")
      result.merge_kv("beta", "one")
      result.merge_kv("beta", "two")
      result.merge_kv("beta", "four")

      result.clear_meta("beta", "one")
      expect(result.meta["beta"]).to eq(%w[two four])

      result.clear_meta("*", "two")
      expect(result.meta).to eq({ "alpha" => %w[one three], "beta" => ["four"] })

      result.clear_meta("alpha", "*")
      expect(result.meta).to eq({ "beta" => ["four"] })
    end
  end
end
