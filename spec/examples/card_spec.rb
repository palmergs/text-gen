# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Playing Cards" do
  # Helper to convert simple item format to full segment format
  def build_item(segments:, meta: {}, filters: [], value: nil, weight: 1)
    parsed_segments = Text::Gen::Segment::Parser.parse(segments)

    # If there's a value and only one segment and it's a constant, add value to the segment
    if value && parsed_segments.size == 1 && parsed_segments.first["type"] == "constant"
      parsed_segments.first["value"] = value
    end

    item = {
      "segments" => parsed_segments,
      "meta" => meta,
      "filters" => filters,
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

  let(:card_suite) do
    build_builder(
      items: [
        build_item(segments: "hearts", meta: { "dwarf" => ["copper"], "symbol" => ["♥"] }),
        build_item(segments: "clubs", meta: { "dwarf" => ["iron"], "symbol" => ["♣"] }),
        build_item(segments: "diamonds", meta: { "dwarf" => ["gold"], "symbol" => ["♦"] }),
        build_item(segments: "spades", meta: { "dwarf" => ["lead"], "symbol" => ["♠"] })
      ]
    )
  end

  let(:card_face) do
    build_builder(
      items: [
        build_item(segments: "ace", meta: { "dwarf" => ["throne"] }, value: 1),
        build_item(segments: "2", meta: { "dwarf" => ["flake"] }, value: 2),
        build_item(segments: "3", value: 3),
        build_item(segments: "4", value: 4),
        build_item(segments: "5", value: 5),
        build_item(segments: "6", value: 6),
        build_item(segments: "7", value: 7),
        build_item(segments: "8", value: 8),
        build_item(segments: "9", value: 9),
        build_item(segments: "10", meta: { "dwarf" => ["dagger"] }, value: 10),
        build_item(segments: "jack", meta: { "dwarf" => ["axe"] }, value: 10),
        build_item(segments: "queen", meta: { "dwarf" => ["scepter"] }, value: 10),
        build_item(segments: "king", meta: { "dwarf" => ["crown"] }, value: 10)
      ]
    )
  end

  let(:playing_card) do
    build_builder(
      items: [
        build_item(
          segments: "[card-face] of [card-suite]",
          meta: { "dwarf" => ["[card-suite] [card-face]"] }
        )
      ]
    )
  end

  let(:lookup) do
    lambda { |key|
      case key
      when "playing-card"
        playing_card
      when "card-face"
        card_face
      when "card-suite"
        card_suite
      end
    }
  end

  it "can generate a card" do
    runner = Text::Gen::Runner.new(key: "playing-card", lookup:,
                                   filters: [{ "type" => "distinct", "key" => "playing-card" }])
    puts "Poker hand:"
    results = runner.run(count: 26)
    set = Set.new
    results.each do |res|
      puts "#{res.text} (#{res.value})"
      set << res.text
      expect(res.value).to be > 0
    end
    expect(set.count).to eq(26)
  end

  it "can generate a fantasy dwarf card" do
    runner = Text::Gen::Runner.new(key: "playing-card", lookup:,
                                   filters: [{ "type" => "locale", "key" => "dwarf" }])
    puts "Poker hand:"
    results = runner.run(count: 5)
    results.each do |res|
      puts "#{res.text} (#{res.value})"
      expect(res.value).to be > 0
    end
  end
end
