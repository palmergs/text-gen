# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Latin Slogan" do
  let(:latin_verb) do
    { "key" => "latin-verb",
      "strategy" => "weighted",
      "items" =>
      [{ "segments" => [{ "meta" => {}, "text" => "vici", "type" => "constant", "match" => "vici", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "english" => ["to conquer"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "veni", "type" => "constant", "match" => "veni", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "english" => ["to come"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "vidi", "type" => "constant", "match" => "vidi", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "english" => ["to see"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "dormivi", "type" => "constant", "match" => "dormivi", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "english" => ["to sleep"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "audivi", "type" => "constant", "match" => "audivi", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "english" => ["to hear"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "clamitavi", "type" => "constant", "match" => "clamitavi", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "engish" => ["to yell"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "flevi", "type" => "constant", "match" => "flevi", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "english" => ["to weep"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "cenavi", "type" => "constant", "match" => "cenavi", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "english" => ["to eat"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "bibi", "type" => "constant", "match" => "bibi", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "english" => ["to drink"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "cucurri", "type" => "constant", "match" => "cucurri", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "english" => ["to run", "to rush"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "adscendi", "type" => "constant", "match" => "adscendi", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "english" => ["to climb"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "scandi", "type" => "constant", "match" => "scandi", "filters" => [] }],
         "meta" => { "tense" => %w[perfect active indicative], "engish" => ["to ascend"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "rosi", "type" => "constant", "match" => "rosi", "filters" => [] }],
         "meta" => { "tense" => %w[active indicative perfect], "engish" => ["to gnaw"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "scripsi", "type" => "constant", "match" => "scripsi", "filters" => [] }],
         "meta" => { "tense" => %w[active indicative perfect], "english" => ["to write"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "legi", "type" => "constant", "match" => "legi", "filters" => [] }],
         "meta" => { "tense" => %w[active indicative perfect], "english" => ["to read"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "ferii", "type" => "constant", "match" => "ferii", "filters" => [] }],
         "meta" => { "tense" => %w[active indicative perfect], "engish" => ["to hit"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "cogitavi", "type" => "constant", "match" => "cogitavi", "filters" => [] }],
         "meta" => { "tense" => %w[perfect indicative active], "english" => ["to think"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 },
       { "segments" => [{ "meta" => {}, "text" => "arbitravi", "type" => "constant", "match" => "arbitravi", "filters" => [] }],
         "meta" => { "tense" => %w[indicative perfect indicative], "english" => ["to judge"] },
         "filters" => [],
         "weight" => 1,
         "value" => 0 }],
      "filters" => [],
      "meta" => {} }
  end

  let(:latin_slogan) do
    { "key" => "latin-slogan",
      "strategy" => "weighted",
      "items" =>
      [{ "segments" =>
         [{ "meta" => {}, "text" => "latin-verb", "type" => "reference", "match" => "[latin-verb]", "filters" => [] },
          { "text" => ", ", "type" => "constant", "match" => ", ", "filters" => [], "meta" => {} },
          { "meta" => {}, "text" => "latin-verb", "type" => "reference", "match" => "[latin-verb]", "filters" => [] },
          { "text" => ", ", "type" => "constant", "match" => ", ", "filters" => [], "meta" => {} },
          { "meta" => {}, "text" => "latin-verb", "type" => "reference", "match" => "[latin-verb]", "filters" => [] }],
         "meta" => {},
         "filters" => [],
         "weight" => 1,
         "value" => 0 }],
      "filters" => [{ "type" => "titleize" }, { "key" => "latin-verb", "type" => "distinct" }],
      "meta" => {} }
  end

  let(:lookup) do
    lambda { |key|
      case key
      when "latin-verb" then latin_verb
      when "latin-slogan" then latin_slogan
      end
    }
  end

  # Regression: when a duplicate verb is drawn while resolving the 3-verb slogan,
  # the distinct filter on the parent builder was causing nil segments to be silently
  # dropped (producing malformed slogans like "Vici, , Vidi") instead of retrying
  # for a slogan with three distinct verbs.
  it "generates slogans with three distinct verbs" do
    runner = Text::Gen::Runner.new(key: "latin-slogan", lookup:, max_attempts: 50)
    results = runner.run(count: 10)

    expect(results.length).to eq(10)
    results.each do |result|
      verbs = result.text.split(", ")
      expect(verbs.length).to eq(3), "Expected 3-verb slogan but got: #{result.text.inspect}"
      expect(verbs.uniq.length).to eq(3), "Expected distinct verbs but got duplicates in: #{result.text.inspect}"
    end
  end
end
