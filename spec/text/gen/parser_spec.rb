# frozen_string_literal: true

require "spec_helper"

RSpec.describe Text::Gen::Segment::Parser do
  it "parses number before constant" do
    segments = Text::Gen::Segment::Parser.parse("The 4 winds")
    expect(segments.length).to eq(3)
    expect(segments[0]["type"]).to eq("constant")
    expect(segments[1]["type"]).to eq("number")
    expect(segments[2]["type"]).to eq("constant")
  end

  it "parses dice including take highest" do
    [
      "Strength [3d6]",
      "Constitution [4d6^3]",
      "Dexterity [4d6`3]",
      "Intelligence [5d6~3]",
      "Wisdom [2d6+6]",
      "Charisma [3d6]"
    ].each do |attribute|
      segments = Text::Gen::Segment::Parser.parse(attribute)
      expect(segments.length).to eq(2)
      expect(segments[0]["type"]).to eq("constant")
      expect(segments[1]["type"]).to eq("dice")
    end
  end

  it "parses references with categories" do
    segments = Text::Gen::Segment::Parser.parse("[test][text:test][test:test:test]")
    expect(segments.length).to eq(3)
    expect(segments[0]["type"]).to eq("reference")
    expect(segments[1]["type"]).to eq("reference")
    expect(segments[2]["type"]).to eq("reference")
    expect(segments[2]["text"]).to eq("test:test:test")
  end

  it "parses references with parent and ancestor separators" do
    segments = Text::Gen::Segment::Parser.parse("[test>test][test>>test]")
    expect(segments.length).to eq(2)
    expect(segments[0]["type"]).to eq("reference")
    expect(segments[0]["text"]).to eq("test>test")
    expect(segments[1]["type"]).to eq("reference")
    expect(segments[1]["text"]).to eq("test>>test")
  end
end
