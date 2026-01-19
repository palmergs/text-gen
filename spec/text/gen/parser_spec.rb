require "spec_helper"

RSpec.describe Text::Gen::Segment::Parser do

  it "parser number before constant" do
    segments = Text::Gen::Segment::Parser.parse("The 4 winds")
    pp segments
    expect(segments.length).to eq(3)
    expect(segments[0]["type"]).to eq("constant")
    expect(segments[1]["type"]).to eq("number")
    expect(segments[2]["type"]).to eq("constant")
  end
end
