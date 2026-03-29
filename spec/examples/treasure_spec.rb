# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Example treasure generation", type: :feature do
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

  let(:treasure_container) do
    build_builder(
      items: [
        build_item(
          segments: "a small chest containing [random-coin-stack] and [random-gem]",
          meta: { "item" => "chest-small-wooden" }
        ),
        build_item(segments: "a linen sack containing [random-coin-stack]"),
        build_item(segments: "a leather pouch containg [random-coin-stack]"),
        build_item(segments: "a wooden box containing [random-coin-stack] and [random-gem]"),
        build_item(segments: "a stack of [random-coin-stack]"),
        build_item(segments: "a cloth sack containing [random-coin-stack], [random-gem], and [random-art]")
      ]
    )
  end

  let(:random_coin_stack) do
    build_builder(
      filters: [{ "type" => "pluralize" }],
      items: [
        build_item(segments: "[3d10x10] [random-coin]", weight: 1),
        build_item(segments: "[3d8x10] [random-coin]", weight: 1),
        build_item(segments: "[2d6x10] [random-coin]", weight: 2),
        build_item(segments: "[2d4x4] [random-coin]", weight: 4),
        build_item(segments: "[2d4] [random-coin]", weight: 8)
      ]
    )
  end

  let(:random_coin) do
    build_builder(
      items: [
        build_item(segments: "copper coin", weight: 8, value: 1,
                   meta: { "item" => "coin-copper", "material" => "copper" }),
        build_item(segments: "silver coin", weight: 4, value: 10,
                   meta: { "item" => "coin-silver", "material" => "silver" }),
        build_item(segments: "electrum coin", weight: 3, value: 100,
                   meta: { "item" => "coin-electrum", "material" => "electrum" }),
        build_item(segments: "gold coin", weight: 2, value: 1000,
                   meta: { "item" => "coin-gold", "material" => "gold" }),
        build_item(segments: "platinum coin", weight: 1, value: 10_000,
                   meta: { "item" => "coin-platinum", "material" => "platinum" })
      ]
    )
  end

  let(:random_gem) do
    build_builder(
      filters: [{ "type" => "pluralize" }],
      items: [
        build_item(segments: "[d10] small topaz", weight: 4, value: 100,
                   meta: { "item" => "gem-topaz" }),
        build_item(segments: "[d8] small emerald", weight: 3, value: 900,
                   meta: { "item" => "gem-emerald" }),
        build_item(segments: "[d6] small sapphire", weight: 2, value: 800,
                   meta: { "item" => "gem-sapphire" }),
        build_item(segments: "[d4] small ruby", weight: 1, value: 1000,
                   meta: { "item" => "gem-ruby" }),
        build_item(segments: "[d4] small diamond", weight: 1, value: 10_000,
                   meta: { "item" => "gem-diamond" })
      ]
    )
  end

  let(:random_art) do
    build_builder(
      filters: [{ "type" => "pluralize" }],
      items: [
        build_item(segments: "a small silver mirror", weight: 4, value: 80,
                   meta: { "item" => "art-silver-mirror", "material" => "silver" }),
        build_item(segments: "a set of [2d4] silver spoon", weight: 3, value: 80,
                   filters: [
                     { "type" => "pluralize" },
                     { "type" => "swap", "key" => "digit" }
                   ],
                   meta: { "item" => "art-silver-spoon", "material" => "silver" })
      ]
    )
  end

  let(:lookup) do
    lambda { |key|
      case key
      when "treasure-container"
        treasure_container
      when "random-coin-stack"
        random_coin_stack
      when "random-coin"
        random_coin
      when "random-gem"
        random_gem
      when "random-art"
        random_art
      end
    }
  end

  it "can generate a treasure description" do
    runner = Text::Gen::Runner.new(key: "treasure-container", lookup:)
    result = runner.run.first
    puts "#{result.text} ($#{(result.value.to_f / 100.0).round(2)})"
    expect(result.text).not_to be_empty
  end

  # TODO: Fix this test - need to verify filter behavior for material metadata
  it "can filter treasure to exclude gold and platinum" do
    runner = Text::Gen::Runner.new(
      key: "treasure-container",
      lookup:,
      filters: [
        { "type" => "exclude", "key" => "material", "value" => "gold" },
        { "type" => "exclude", "key" => "material", "value" => "platinum" }
      ]
    )
    result = runner.run.first
    puts "#{result.text} ($#{(result.value.to_f / 100.0).round(2)})"
    expect(result.text).not_to be_empty
  end

  it "can return a list of references used in the builder" do
    investigator = Text::Gen::Investigator.new(key: "treasure-container", lookup:)
    keys = investigator.investigate
    puts "Buidlers by key: #{keys}"
  end
end
