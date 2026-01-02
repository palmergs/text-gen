# frozen_string_literal: true

RSpec.describe Text::Gen::Result do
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
