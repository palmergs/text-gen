# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Metadata" do
  # Helper to convert simple item format to full segment format
  def build_item(segments:, meta: {}, filters: [], value: nil, weight: 1)
    item = {
      "segments" => Text::Gen::Segment::Parser.parse(segments),
      "meta" => meta,
      "filters" => [],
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

  let(:city_name) do
    build_builder(
      strategy: "weighted",
      filters: [{ "type" => "titleize" }],
      items: [
        build_item(segments: "[base-city-name]", weight: 10),
        build_item(segments: "fort [base-city-name]", meta: { "feature" => "fort" }),
        build_item(segments: "[city-descriptor] [base-city-name]")
      ]
    )
  end

  let(:base_city_name) do
    build_builder(
      items: [
        build_item(segments: "[city-founder][city-location]"),
        build_item(segments: "[city-founder][city-size]"),
        build_item(segments: "[city-feature][city-location]"),
        build_item(segments: "[city-location][city-size]"),
        build_item(segments: "[city-feature][city-location]"),
        build_item(segments: "[city-location][city-size]"),
        build_item(segments: "[color][city-location]")
      ]
    )
  end

  let(:city_descriptor) do
    build_builder(
      items: build_items_from_strings(%w[north south east west upper lower old new])
    )
  end

  let(:city_founder) do
    build_builder(
      items: [
        build_item(segments: "knights", meta: { "founder" => "soldier" }),
        build_item(segments: "kings", meta: { "founder" => %w[royalty male] }),
        build_item(segments: "queens", meta: { "founder" => %w[royalty female] }),
        build_item(segments: "earls", meta: { "founder" => "nobility" }),
        build_item(segments: "dukes", meta: { "founder" => "nobility" }),
        build_item(segments: "wardens", meta: { "founder" => "soldier" })
      ]
    )
  end

  let(:city_size) do
    build_builder(
      items: build_items_from_strings(%w[burg borough town ville ton])
    )
  end

  let(:color) do
    build_builder(
      items: build_items_from_strings(%w[red green white black grey])
    )
  end

  let(:city_feature) do
    build_builder(
      items: [
        build_item(segments: "oak", meta: { "feature" => "forest" }),
        build_item(segments: "elm", meta: { "feature" => "forest" }),
        build_item(segments: "yew", meta: { "feature" => "forest" }),
        build_item(segments: "holly", meta: { "feature" => "forest" }),
        build_item(segments: "laurel", meta: { "feature" => "forest" }),
        build_item(segments: "aspen", meta: { "feature" => "forest" }),
        build_item(segments: "birch", meta: { "feature" => "forest" }),
        build_item(segments: "pine", meta: { "feature" => "forest" }),
        build_item(segments: "iron", meta: { "feature" => "mine", "resource" => "iron" }),
        build_item(segments: "gold", meta: { "feature" => "mine", "resource" => "gold" }),
        build_item(segments: "silver", meta: { "feature" => "mine", "resource" => "silver" }),
        build_item(segments: "copper", meta: { "feature" => "mine", "resource" => "copper" }),
        build_item(segments: "guards", meta: { "feature" => "fort", "founder" => "soldier" })
      ]
    )
  end

  let(:city_location) do
    build_builder(
      items: [
        build_item(segments: "dale", meta: { "location" => "valley" }),
        build_item(segments: "bridge", meta: { "location" => "river" }),
        build_item(segments: "ridge", meta: { "location" => "mountain" }),
        build_item(segments: "field", meta: { "location" => "plain" }),
        build_item(segments: "meadow", meta: { "location" => "plain" }),
        build_item(segments: "yard", meta: { "location" => "plain" }),
        build_item(segments: "port", meta: { "location" => "coast", "feature" => "harbor" }),
        build_item(segments: "dam", meta: { "location" => "river", "feature" => "dam" }),
        build_item(segments: "fall", meta: { "location" => "river", "feature" => "waterfall" }),
        build_item(segments: "wood", meta: { "location" => "forest" }),
        build_item(segments: "park", meta: { "location" => "forest" }),
        build_item(segments: "grove", meta: { "location" => "forest" }),
        build_item(segments: "brake", meta: { "location" => "forest" }),
        build_item(segments: "wild", meta: { "location" => "forest" }),
        build_item(segments: "hedge", meta: { "location" => "forest" }),
        build_item(segments: "garden", meta: { "location" => "plain" }),
        build_item(segments: "shore", meta: { "location" => "coast" }),
        build_item(segments: "guard", meta: { "feature" => "fort" })
      ]
    )
  end

  let(:lookup) do
    lambda { |key|
      case key
      when "city-name"
        city_name
      when "base-city-name"
        base_city_name
      when "city-descriptor"
        city_descriptor
      when "city-founder"
        city_founder
      when "city-size"
        city_size
      when "color"
        color
      when "city-feature"
        city_feature
      when "city-location"
        city_location
      end
    }
  end

  it "can generate city names" do
    runner = Text::Gen::Runner.new(key: "city-name", lookup:)
    results = runner.run(count: 10)
    results.each do |r|
      puts "#{r.text} (#{r.meta})"
    end
  end

  it "can generate a city on the coast" do
    # NOTE: if flaky, increase the max attempts value
    runner = Text::Gen::Runner.new(
      key: "city-name",
      lookup:,
      max_attempts: 30,
      request_filters: [{ "type" => "match", "key" => "location", "value" => "coast" }]
    )
    results = runner.run(count: 10)
    results.each do |r|
      puts "#{r.text} (#{r.meta})"
    end
  end

  it "can generate a city not near water" do
    # NOTE: if flaky increase the max attempts value
    runner = Text::Gen::Runner.new(
      key: "city-name",
      lookup:,
      max_attempts: 30,
      request_filters: [
        { "type" => "exclude", "key" => "location", "value" => "coast" },
        { "type" => "exclude", "key" => "location", "value" => "river" }
      ]
    )
    results = runner.run(count: 10)
    results.each do |r|
      puts "#{r.text} (#{r.meta})"
    end
  end
end
