# frozen_string_literal: true

RSpec.describe Text::Gen::Runner do
  describe "sample strategy" do
    let(:sample) do
      {
        "strategy" => "sample:3d2",
        "items" => [
          { "segments" => [{ "text" => "three" }] },
          { "segments" => [{ "text" => "four" }] },
          { "segments" => [{ "text" => "five" }] },
          { "segments" => [{ "text" => "six" }] }
        ]
      }
    end
    let(:lookup) { ->(_key) { sample } }
    let(:runner) { Text::Gen::Runner.new(key: "sample", lookup:) }

    it "generates a bell curve using dice" do
      results = runner.run(count: 1000)
      hsh = results.each_with_object(Hash.new { |h, k| h[k] = 0 }) do |item, acc|
        acc[item.text] += 1
      end
      pp hsh
      expect(hsh["four"]).to be > hsh["three"]
      expect(hsh["four"]).to be > hsh["six"]
    end

    it "simple samples without dice" do
      sample["strategy"] = "sample"
      results = runner.run(count: 1000)
      hsh = results.each_with_object(Hash.new { |h, k| h[k] = 0 }) do |item, acc|
        acc[item.text] += 1
      end
      pp hsh

      avg = hsh.values.sum.to_f / hsh.size
      expect(hsh["four"].to_f - avg).to be_within(avg / 8.0).of(0),
                                        "Unexpected outlier for 'four': #{hsh["four"]} vs #{avg}"
      expect(hsh["six"].to_f - avg).to be_within(avg / 8.0).of(0),
                                       "Unexpected outlier for 'six': #{hsh["six"]} vs #{avg}"
    end
  end

  describe "weighted strategy" do
    let(:weighted) do
      {
        "strategy" => "weighted",
        "items" => [
          { "segments" => [{ "text" => "copper" }], "weight" => 500, "value" => 1 },
          { "segments" => [{ "text" => "silver" }], "weight" => 100, "value" => 10 },
          { "segments" => [{ "text" => "gold" }], "weight" => 20, "value" => 100 },
          { "segments" => [{ "text" => "platinum" }], "weight" => 2, "value" => 500 }
        ]
      }
    end
    let(:lookup) { ->(_key) { weighted } }
    let(:runner) { Text::Gen::Runner.new(key: "weighted", lookup:) }

    it "selected high weight items more often than low weight items" do
      results = runner.run(count: 1000)
      hsh = results.each_with_object({}) do |item, acc|
        acc[item.text] ||= 0
        acc[item.text] += 1
      end
      expect(hsh["copper"]).to be > hsh["silver"]
      expect(hsh["silver"]).to be > hsh["gold"]
      expect(hsh["gold"]).to be > (hsh["platinum"] || 0)
      pp hsh
    end
  end

  describe "weighted with dice strategy" do
    let(:weighted_with_dice) do
      {
        "strategy" => "weighted:2d6",
        "items" => [
          { "segments" => [{ "text" => "very bad" }], "weight" => 1 },
          { "segments" => [{ "text" => "common" }], "weight" => 10 },
          { "segments" => [{ "text" => "can't happen" }], "weight" => 1 }
        ]
      }
    end
    let(:lookup) { ->(_key) { weighted_with_dice } }
    let(:runner) { Text::Gen::Runner.new(key: "weighted_with_dice", lookup:) }

    it "weighted with random can exclude values outside the dice range" do
      results = runner.run(count: 1000)
      hsh = results.each_with_object({}) do |item, acc|
        acc[item.text] ||= 0
        acc[item.text] += 1
      end
      pp hsh
      expect(hsh["very bad"]).to be < hsh["common"]
      expect(hsh["can't happen"]).to be_nil
    end

    it "treats dice as a weighted strategy" do
      weighted_with_dice["strategy"] = "2d6"
      results = runner.run(count: 1000)
      hsh = results.each_with_object({}) do |item, acc|
        acc[item.text] ||= 0
        acc[item.text] += 1
      end
      pp hsh
      expect(hsh["very bad"]).to be < hsh["common"]
      expect(hsh["can't happen"]).to be_nil
    end
  end

  describe "weighted with wildcard strategy" do
    let(:simple_builder) do
      {
        "strategy" => "sample",
        "items" => [
          { "segments" => [{ "text" => "one" }] },
          { "segments" => [{ "text" => "two" }] },
          { "segments" => [{ "text" => "three" }] },
          { "segments" => [{ "text" => "four" }] },
          { "segments" => [{ "text" => "five" }] },
          { "segments" => [{ "text" => "six" }] }
        ]
      }
    end
    let(:weighted_with_wildcard) do
      {
        "strategy" => "weighted",
        "items" => [
          { "segments" => [{ "type" => "reference", "text" => "simple_builder" }], "weight" => "*" },
          { "segments" => [{ "text" => "outer" }], "weight" => "1" }
        ]
      }
    end
    let(:lookup) { ->(key) { key == "simple_builder" ? simple_builder : weighted_with_wildcard } }
    let(:runner) { Text::Gen::Runner.new(key: "weighted_with_wildcard", lookup:) }

    it "wildcard calculates the number of entries in the first referenced segment for an item as the weight" do
      results = runner.run(count: 1000)
      hsh = results.each_with_object({}) do |item, acc|
        acc[item.text] ||= 0
        acc[item.text] += 1
      end
      pp hsh
      avg = hsh.values.sum.to_f / hsh.size
      hsh.each do |k, v|
        expect(avg - v.to_f).to be_within(avg / 4.0).of(0), "Expected #{k} to be roughly #{avg} but was #{v}"
      end
    end
  end

  describe "sequence strategy" do
    let(:attributes) do
      {
        "strategy" => "sequence:<br>",
        "items" => [
          {
            "segments" => [
              { "text" => "3d6", "type" => "dice" },
              { "text" => " Strength", "type" => "constant" }
            ],
            "weight" => 100
          },
          {
            "segments" => [
              { "text" => "3d6", "type" => "dice" },
              { "text" => " Constitution", "type" => "constant" }
            ]
          },
          {
            "segments" => [
              { "text" => "3d6", "type" => "dice" },
              { "text" => " Dexterity", "type" => "constant" }
            ]
          },
          {
            "segments" => [
              { "text" => "3d6", "type" => "dice" },
              { "text" => " Intelligence", "type" => "constant" }
            ]
          },
          {
            "segments" => [
              { "text" => "3d6", "type" => "dice" },
              { "text" => " Wisdom", "type" => "constant" }
            ]
          },
          {
            "segments" => [
              { "text" => "3d6", "type" => "dice" },
              { "text" => " Charisma", "type" => "constant" }
            ]
          },
          {
            "segments" => ["psionic"],
            "weight" => 30
          }
        ]
      }
    end
    let(:lookup) { ->(key) { attributes if key == "attributes" } }
    let(:runner) { Text::Gen::Runner.new(key: "attributes", lookup:) }

    it "generates a sequence of values with a selected separator" do
      results = runner.run(count: 10)
      puts results.first.text
      expect(results.first.text).to match(/Wisdom<br>/)
    end
  end
end
