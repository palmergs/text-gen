# frozen_string_literal: true

RSpec.describe Text::Gen::Runner do
  describe "random strategy" do
    let(:random) do
      {
        "strategy" => "random:3d2",
        "items" => [
          { "segments" => [{ "text" => "three" }] },
          { "segments" => [{ "text" => "four" }] },
          { "segments" => [{ "text" => "five" }] },
          { "segments" => [{ "text" => "six" }] }
        ]
      }
    end
    let(:lookup) { ->(_key) { random } }
    let(:runner) { Text::Gen::Runner.new(key: "random", lookup:) }

    it "generates a bell curve using dice" do
      results = runner.run(count: 1000)
      hsh = results.each_with_object(Hash.new { |h, k| h[k] = 0 }) do |item, acc|
        acc[item.text] += 1
      end
      pp hsh
    end
  end

  describe "weighted strategy" do
    let(:weighted) do
      {
        "strategy" => "weighted",
        "items" => [
          { "segments" => [{ "text" => "copper" }], "weight" => 1000, "value" => 1 },
          { "segments" => [{ "text" => "silver" }], "weight" => 100, "value" => 10 },
          { "segments" => [{ "text" => "gold" }], "weight" => 10, "value" => 100 },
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
