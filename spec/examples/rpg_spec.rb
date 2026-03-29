# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Example D&D-style attributes", type: :feature do
  # Helper to convert simple item format to full segment format
  def build_item(segments:, meta: {}, value: nil, weight: 1)
    item = {
      "segments" => Text::Gen::Segment::Parser.parse(segments),
      "meta" => meta,
      "filters" => [],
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
        build_item(segments: "3 (-3)", value: 3, weight: 1, meta: { "bonus" => -3 }),
        build_item(segments: "4 (-2)", value: 4, weight: 1, meta: { "bonus" => -2 }),
        build_item(segments: "5 (-2)", value: 5, weight: 1, meta: { "bonus" => -2 }),
        build_item(segments: "6 (-1)", value: 6, weight: 1, meta: { "bonus" => -1 }),
        build_item(segments: "7 (-1)", value: 7, weight: 1, meta: { "bonus" => -1 }),
        build_item(segments: "8 (-1)", value: 8, weight: 1, meta: { "bonus" => -1 }),
        build_item(segments: "9", value: 9, weight: 1, meta: { "bonus" => 0 }),
        build_item(segments: "10", value: 10, weight: 1, meta: { "bonus" => 0 }),
        build_item(segments: "11", value: 11, weight: 1, meta: { "bonus" => 0 }),
        build_item(segments: "12", value: 12, weight: 1, meta: { "bonus" => 0 }),
        build_item(segments: "13 (+1)", value: 13, weight: 1, meta: { "bonus" => 1 }),
        build_item(segments: "14 (+1)", value: 14, weight: 1, meta: { "bonus" => 1 }),
        build_item(segments: "15 (+1)", value: 15, weight: 1, meta: { "bonus" => 1 }),
        build_item(segments: "16 (+2)", value: 16, weight: 1, meta: { "bonus" => 2 }),
        build_item(segments: "17 (+2)", value: 17, weight: 1, meta: { "bonus" => 2 }),
        build_item(segments: "18 (+3)", value: 18, weight: 1, meta: { "bonus" => 3 })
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
