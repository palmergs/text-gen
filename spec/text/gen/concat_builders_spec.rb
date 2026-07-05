# frozen_string_literal: true

RSpec.describe Text::Gen::Runner do
  describe "concat key" do
    let(:builder1) do
      {
        "key" => "builder1",
        "strategy" => "sample",
        "filters" => [],
        "meta" => { "alpha" => %w[one two] },
        "items" => [
          { "segments" => [{ "text" => "one-a" }], "weight" => 10 },
          { "segments" => [{ "text" => "one-b" }] },
          { "segments" => [{ "text" => "one-c" }] },
          { "segments" => [{ "text" => "one-d" }] }
        ]
      }
    end

    let(:builder2) do
      {
        "key" => "builder2",
        "strategy" => "sample",
        "filters" => [],
        "meta" => { "alpha" => %w[three four], "beta" => ["five"] },
        "items" => [
          { "segments" => [{ "text" => "two-a" }], "weight" => 10 },
          { "segments" => [{ "text" => "two-b" }] },
          { "segments" => [{ "text" => "two-c" }] },
          { "segments" => [{ "text" => "two-d" }] }
        ]
      }
    end

    let(:lookup) do
      lambda { |key|
        return builder1 if key == "builder1"
        return builder2 if key == "builder2"

        raise "What's going on?!?"
      }
    end

    let(:runner) { Text::Gen::Runner.new(key: "builder1+builder2", lookup:) }

    it "generates results from both lists" do
      results = runner.run(count: 20_000)
      hsh = results.each_with_object({}) { |r, h| h[r.text] = (h[r.text] || 0) + 1 }
      pp hsh
      expect(hsh.values.count).to eq(8)

      avg = hsh.values.sum / hsh.size.to_f
      hsh.each do |k, v|
        expect(avg - v.to_f).to be_within(avg / 5.0).of(0), "Expected #{k} to be roughly #{avg} but was #{v}"
      end
    end

    it "generates weighted results from both lists if both lists are weighted without dice" do
      builder1["strategy"] = "weighted"
      builder2["strategy"] = "weighted"
      results = runner.run(count: 20_000)
      hsh = results.each_with_object({}) { |r, h| h[r.text] = (h[r.text] || 0) + 1 }
      pp hsh
      expect(hsh.values.count).to eq(8)
      expect(hsh["two-a"] / hsh["one-b"]).to be_within(2.0).of(10.0),
                                             "Expected to see the weighted roughly 10x more than the non-weighted"
    end
  end
end
