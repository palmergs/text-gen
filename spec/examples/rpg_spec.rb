# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Example D&D-style attributes", type: :feature do
  # Helper to convert simple item format to full segment format
  def build_item(segments:, meta: {}, multiplier: 1, value: nil, weight: 1)
    item = {
      "segments" => Text::Gen::Segment::Parser.parse(segments),
      "meta" => meta,
      "filters" => [],
      "multiplier" => multiplier,
      "weight" => weight
    }
    item["value"] = value if value
    item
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

  let(:attributes) do
    build_builder(
      strategy: "sequence:newline",
      filters: [{ "type" => "separator", "key" => "newline" }],
      items: [
        build_item(segments: "[attribute-value] STR", weight: 100),
        build_item(segments: "[attribute-value] CON", weight: 100),
        build_item(segments: "[attribute-value] DEX", weight: 100),
        build_item(segments: "[attribute-value] WIS", weight: 100),
        build_item(segments: "[attribute-value] INT", weight: 100),
        build_item(segments: "[attribute-value] CHR", weight: 100)
      ]
    )
  end

  let(:attribute_value) do
    build_builder(
      strategy: "random:6d6^3", # Pick highest 3 of 6
      items: [
        build_item(segments: "3 (-3)", multiplier: 3, value: 1, weight: 1, meta: { "bonus" => -3 }),
        build_item(segments: "4 (-2)", multiplier: 4, value: 1, weight: 1, meta: { "bonus" => -2 }),
        build_item(segments: "5 (-2)", multiplier: 5, value: 1, weight: 1, meta: { "bonus" => -2 }),
        build_item(segments: "6 (-1)", multiplier: 6, value: 1, weight: 1, meta: { "bonus" => -1 }),
        build_item(segments: "7 (-1)", multiplier: 7, value: 1, weight: 1, meta: { "bonus" => -1 }),
        build_item(segments: "8 (-1)", multiplier: 8, value: 1, weight: 1, meta: { "bonus" => -1 }),
        build_item(segments: "9", multiplier: 9, value: 1, weight: 1, meta: { "bonus" => 0 }),
        build_item(segments: "10", multiplier: 10, value: 1, weight: 1, meta: { "bonus" => 0 }),
        build_item(segments: "11", multiplier: 11, value: 1, weight: 1, meta: { "bonus" => 0 }),
        build_item(segments: "12", multiplier: 12, value: 1, weight: 1, meta: { "bonus" => 0 }),
        build_item(segments: "13 (+1)", multiplier: 13, value: 1, weight: 1, meta: { "bonus" => 1 }),
        build_item(segments: "14 (+1)", multiplier: 14, value: 1, weight: 1, meta: { "bonus" => 1 }),
        build_item(segments: "15 (+1)", multiplier: 15, value: 1, weight: 1, meta: { "bonus" => 1 }),
        build_item(segments: "16 (+2)", multiplier: 16, value: 1, weight: 1, meta: { "bonus" => 2 }),
        build_item(segments: "17 (+2)", multiplier: 17, value: 1, weight: 1, meta: { "bonus" => 2 }),
        build_item(segments: "18 (+3)", multiplier: 18, value: 1, weight: 1, meta: { "bonus" => 3 })
      ]
    )
  end

  let(:lookup) do
    lambda { |key|
      case key
      when "attributes"
        attributes
      when "attribute-value"
        attribute_value
      end
    }
  end

  it "can generate an attribute list" do
    runner = Text::Gen::Runner.new(key: "attributes", lookup:)
    results = runner.run
    puts "D&D Character Attributes:"
    results.each do |result|
      puts "#{result.text} (value: #{result.value})\n"
    end
  end
end
