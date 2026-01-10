# frozen_string_literal: true

RSpec.describe Text::Gen::Runner do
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
    let(:lookup) { ->(key) { weighted if key == "weighted" } }
    let(:runner) do
      runner = Text::Gen::Runner.new(key: "weighted", lookup:)
      runner.locale = "klingon"
      runner
    end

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

  describe "sequence strategy" do
    let(:attributes) do
      {
        "strategy" => "sequence",
        "items" => [
          {
            "segments" => [
              { "text" => "3d6", "type" => "dice" },
              { "text" => " Strength", "type" => "constant" }
            ]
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
          }
        ],
        "filters" => [
          { "type" => "separator", "key" => "newline" }
        ]
      }
    end
    let(:lookup) { ->(key) { attributes if key == "attributes" } }
    let(:runner) { Text::Gen::Runner.new(key: "attributes", lookup:) }

    it "generates a sequence of values with a selected separator" do
      results = runner.run
      puts results.first.text
    end
  end
end
