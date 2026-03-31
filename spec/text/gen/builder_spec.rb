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

    it "applies item-level swap and pluralize filters to the assembled text" do
      song_type = {
        "meta" => {},
        "filters" => [],
        "items" => [
          { "segments" => [{ "text" => "ballad", "type" => "constant" }], "meta" => {}, "filters" => [] },
          { "segments" => [{ "text" => "song", "type" => "constant" }], "meta" => {}, "filters" => [] }
        ]
      }

      # monster without capitalize so we can check pluralization cleanly
      plain_monster = {
        "meta" => {},
        "filters" => [],
        "items" => [
          { "segments" => [{ "text" => "goblin", "type" => "constant" }], "meta" => {}, "filters" => [] }
        ]
      }

      song_builder = {
        "meta" => {},
        "filters" => [],
        "items" => [
          {
            "segments" => [
              { "meta" => {}, "text" => "The ", "type" => "constant", "match" => "The ", "filters" => [] },
              { "meta" => {}, "text" => "song-type", "type" => "reference", "match" => "[song-type]", "filters" => [] },
              { "meta" => {}, "text" => " of the ", "type" => "constant", "match" => " of the ", "filters" => [] },
              { "meta" => {}, "text" => "d4", "type" => "dice", "match" => "[d4]", "filters" => [] },
              { "meta" => {}, "text" => " ", "type" => "constant", "match" => " ", "filters" => [] },
              { "meta" => {}, "text" => "monster", "type" => "reference", "match" => "[monster]", "filters" => [] }
            ],
            "meta" => { "emotion" => ["playful"] },
            "filters" => [{ "type" => "pluralize" }, { "key" => "_digit_without_one_", "type" => "swap" }],
            "weight" => 1,
            "value" => 0
          }
        ]
      }

      scoped_lookup = lambda { |key|
        case key
        when "song-type" then song_type
        when "monster" then plain_monster
        when "song" then song_builder
        end
      }

      runner = Text::Gen::Runner.new(key: "song", lookup: scoped_lookup)
      results = runner.run(count: 10)
      expect(results.size).to eq(10)
      results.each do |result|
        if result.multiplier == 1
          expect(result.text).not_to match("one"), "expected no 'one' text: #{result.text}"
          expect(result.text).to end_with("goblin"), "expected text to not be pluralized: #{result.text}"
        else
          expect(result.text).not_to match(/\d/), "expected no digits but got: #{result.text}"
          expect(result.text).to end_with("goblins"), "expected plural monster but got: #{result.text}"
        end
      end
      pp results.map(&:text)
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
