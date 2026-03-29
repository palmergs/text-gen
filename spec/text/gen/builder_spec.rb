# frozen_string_literal: true

RSpec.describe Text::Gen::Runner do
  let(:dwarf) do
    {
      "meta" => {
        "race" => ["dwarf"],
        "name" => ["first"]
      },
      "filters" => [
        {
          "type" => "titleize"
        }
      ],
      "items" => [
        { "segments" => [{ "text" => "balin", "type" => "constant" }], "meta" => {}, "filters" => [] },
        { "segments" => [{ "text" => "thorin", "type" => "constant" }], "meta" => {}, "filters" => [] },
        { "segments" => [{ "text" => "fili", "type" => "constant" }], "meta" => {}, "filters" => [] },
        { "segments" => [{ "text" => "kili", "type" => "constant" }], "meta" => {}, "filters" => [] },
        { "segments" => [{ "text" => "dwalin", "type" => "constant" }], "meta" => {}, "filters" => [] },
        { "segments" => [{ "text" => "gloin", "type" => "constant" }], "meta" => {}, "filters" => [] },
        { "segments" => [{ "text" => "bombur", "type" => "constant" }], "meta" => {}, "filters" => [] },
        {
          "segments" => [
            { "text" => "dwarf", "type" => "reference" },
            { "text" => " son of ", "type" => "constant" },
            { "text" => "dwarf-parent", "type" => "reference" }
          ],
          "meta" => {},
          "filters" => [
            {
              "type" => "clear", # Don't inherit parent's occupation
              "key" => "occupation",
              "value" => "*"
            }
          ]
        },
        {
          "segments" => [
            { "text" => "dwarf", "type" => "reference" },
            { "text" => " ", "type" => "constant" },
            { "text" => "monster", "type" => "reference" },
            { "text" => "slayer", "type" => "constant" }
          ],
          "meta" => {
            "occupation" => ["hunter"]
          },
          "filters" => []
        }
      ]
    }
  end

  let(:monster) do
    {
      "meta" => {},
      "filters" => [{ "type" => "capitalize" }],
      "items" => [
        { "segments" => [{ "text" => "troll", "type" => "constant" }], "meta" => {}, "filters" => [] },
        { "segments" => [{ "text" => "goblin", "type" => "constant" }], "meta" => {}, "filters" => [] }
      ]
    }
  end

  let(:lookup) do
    lambda { |key|
      if key == "dwarf"
        dwarf
      elsif key == "dwarf-parent"
        dwarf
      elsif key == "monster"
        monster
      end
    }
  end

  let(:runner) { Text::Gen::Runner.new(key: "dwarf", lookup:) }

  describe "builder" do
    it "can generate recursive items" do
      runner = Text::Gen::Runner.new(key: "dwarf", lookup:)
      results = runner.run(count: 10)
      expect(results.size).to eq(10)
      expect(results.first.meta.key?("name")).to be_truthy
      expect(results.first.meta.key?("race")).to be_truthy
      pp results.map(&:to_s)
    end

    it "can generate unique items" do
      runner = Text::Gen::Runner.new(key: "dwarf", lookup:, filters: [{"type" => "distinct", "key" => "dwarf"}])
      results = runner.run(count: 5)
      expect(results.map(&:to_s)).to eq(results.map(&:to_s).uniq)
      pp results.map(&:to_s)
    end

    it "can filter out results that aren't hunters" do
      runner = Text::Gen::Runner.new(
        key: "dwarf",
        lookup:,
        max_attempts: 100, # increase total attempts
        filters: [{ "type" => "match", "key" => "occupation", "value" => "hunter" }]
      )
      results = runner.run(count: 1)
      expect(results.map(&:meta).all? { |hsh| hsh["occupation"].include?("hunter") }).to be_truthy
      pp results.map(&:to_s)
    end

    it "applies segment filters to the referenced builder's output" do
      greeting = {
        "meta" => {},
        "filters" => [],
        "items" => [
          { "segments" => [{ "text" => "hello world", "type" => "constant" }], "meta" => {}, "filters" => [] }
        ]
      }

      main = {
        "meta" => {},
        "filters" => [],
        "items" => [
          {
            "segments" => [
              { "text" => "greeting", "type" => "reference", "filters" => [{ "type" => "upcase" }] }
            ],
            "meta" => {},
            "filters" => []
          }
        ]
      }

      scoped_lookup = lambda { |key|
        case key
        when "greeting" then greeting
        when "main" then main
        end
      }

      runner = Text::Gen::Runner.new(key: "main", lookup: scoped_lookup)
      results = runner.run(count: 1)
      expect(results.first.text).to eq("HELLO WORLD")
    end
  end
end
