# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Generate Tolkeinesque Dwarf Names" do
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

  # Convert filter strings like "function:capitalize" to filter hash format
  def parse_filter(filter_str)
    parts = filter_str.split(":")
    case parts[0]
    when "function"
      { "type" => parts[1] }
    when "meta"
      { "type" => "meta", "key" => parts[1], "value" => parts[2] }
    else
      { "type" => parts[0] }
    end
  end

  let(:dwarf_consonant) do
    build_builder(
      items: build_items_from_strings(%w[b b c d dw f g gl gr h kw m n ph r st t th thr th thr v w x z])
    )
  end

  let(:dwarf_vowel) do
    build_builder(
      items: build_items_from_strings(%w[a e i o u])
    )
  end

  let(:dwarf_consonant_suffix) do
    build_builder(
      items: build_items_from_strings(%w[li four phour lin lin lin len mli rin ren son sen don den])
    )
  end

  let(:dwarf_vowel_suffix) do
    build_builder(
      items: build_items_from_strings(%w[ain oin])
    )
  end

  let(:dwarf_name) do
    build_builder(
      strategy: "weighted",
      filters: [
        { "type" => "capitalize" },
        { "type" => "meta", "key" => "race", "value" => "dwarf" },
        { "type" => "meta", "key" => "name", "value" => "first" }
      ],
      items: [
        build_item(segments: "[dwarf-consonant][dwarf-vowel][dwarf-consonant-suffix]", weight: 20),
        build_item(segments: "[dwarf-vowel][dwarf-consonant-suffix]"),
        build_item(segments: "[dwarf-consonant][dwarf-vowel-suffix]")
      ]
    )
  end

  let(:dwarf_parent) do
    build_builder(
      strategy: "weighted",
      items: [
        build_item(segments: "son of [dwarf-name]", weight: 2),
        build_item(segments: "daughter of [dwarf-name]")
      ]
    )
  end

  let(:dwarf_with_parent) do
    build_builder(
      items: [
        build_item(segments: "[dwarf-name] [dwarf-parent]")
      ]
    )
  end

  let(:lookup) do
    lambda { |key|
      case key
      when "dwarf-consonant"
        dwarf_consonant
      when "dwarf-vowel"
        dwarf_vowel
      when "dwarf-consonant-suffix"
        dwarf_consonant_suffix
      when "dwarf-vowel-suffix"
        dwarf_vowel_suffix
      when "dwarf-name"
        dwarf_name
      when "dwarf-parent"
        dwarf_parent
      when "dwarf-with-parent"
        dwarf_with_parent
      end
    }
  end

  it "can generate a dwarf name" do
    runner = Text::Gen::Runner.new(key: "dwarf-name", lookup:)
    results = runner.run(count: 10)
    puts results.map(&:text).join("\n")
  end

  it "can generate a dwarf name for a known parent" do
    runner = Text::Gen::Runner.new(
      key: "dwarf-with-parent",
      lookup:,
      filters: [{ "type" => "replace", "key" => "dwarf-parent", "value" => "son of Thorin" }]
    )
    results = runner.run(count: 5)
    puts results.map(&:text).join("\n")
    expect(results.first.text).to match(/son of Thorin$/)
  end
end
