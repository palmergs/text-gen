# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Examples from README", type: :feature do
  # Helper to convert simple item format to full segment format
  def build_item(segments:, meta: {}, filters: [], value: nil, weight: 1)
    item = {
      "segments" => Text::Gen::Segment::Parser.parse(segments),
      "meta" => meta,
      "filters" => filters,
      "weight" => weight
    }
    item["value"] = value if value
    item
  end

  # Helper to create items from simple string array
  def build_items_from_strings(strings)
    strings.map { |str| build_item(segments: str) }
  end

  # Helper to create a builder hash
  def build_builder(items:, meta: {}, filters: [], strategy: nil)
    builder = {
      "items" => items,
      "meta" => meta,
      "filters" => filters
    }
    builder["strategy"] = strategy if strategy
    builder
  end

  it "runs the usage example from the README.md file" do
    random_fruit = build_builder(
      filters: [{ "type" => "pluralize" }, { "type" => "titleize" }],
      items: [
        build_item(segments: "[d4] [fruit]")
      ]
    )

    fruit = build_builder(
      items: build_items_from_strings(%w[apple banana orange pear kiwi])
    )

    lookup = lambda { |key|
      case key
      when "random-fruit"
        random_fruit
      when "fruit"
        fruit
      end
    }

    runner = Text::Gen::Runner.new(key: "random-fruit", lookup:)
    result = runner.run.first
    puts result.text # => "3 Bananas"
    expect(result.text).to match(/\d+ [A-Z][a-z]+s?/)
  end

  it "runs the translations example from the README.md file" do
    fruit = build_builder(
      items: [
        build_item(segments: "apple", meta: { "es" => ["manzana"] }),
        build_item(segments: "banana"),
        build_item(segments: "orange"),
        build_item(segments: "pear"),
        build_item(segments: "kiwi", meta: { "alt" => ["a small flightless bird"] })
      ]
    )

    lookup = lambda { |key|
      case key
      when "fruit"
        fruit
      end
    }

    runner = Text::Gen::Runner.new(key: "fruit", lookup:, filters: [
                                     { "type" => "distinct", "key" => "fruit" },
                                     { "type" => "locale", "key" => "es" }
                                   ])

    results = runner.run(count: 5)
    arr = results.map(&:text)
    puts arr.join(", ")
    # Should include manzana for apple when locale is "es"
    expect(arr).to include("manzana")
  end
end
