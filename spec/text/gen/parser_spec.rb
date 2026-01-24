# frozen_string_literal: true

require "spec_helper"

RSpec.describe Text::Gen::Segment::Parser do
  it "parser number before constant" do
    segments = Text::Gen::Segment::Parser.parse("The 4 winds")
    expect(segments.length).to eq(3)
    expect(segments[0]["type"]).to eq("constant")
    expect(segments[1]["type"]).to eq("number")
    expect(segments[2]["type"]).to eq("constant")
  end

  it "parse references with categories" do
    segments = Text::Gen::Segment::Parser.parse("[test][text:test][test:test:test]")
    expect(segments.length).to eq(3)
    expect(segments[0]["type"]).to eq("reference")
    expect(segments[1]["type"]).to eq("reference")
    expect(segments[2]["type"]).to eq("reference")
    expect(segments[2]["text"]).to eq("test:test:test")
  end
end
