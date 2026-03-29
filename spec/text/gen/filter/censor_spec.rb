# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Censor do
  def make_filter(key: nil, value: nil)
    described_class.new({ "type" => "censor", "key" => key, "value" => value }.compact, nil)
  end

  def make_result(text)
    Text::Gen::Result.new(text:, type: :test)
  end

  describe "#result" do
    # Censor requires a store and a builder lookup to generate the censor list.
    # These tests use a test double to simulate the context/store dependency.

    let(:store) { instance_double(Text::Gen::Store) }
    let(:context) { instance_double(Text::Gen::Context, store:) }

    it "returns the result unchanged when key is nil" do
      filter = make_filter
      result = make_result("hero")
      expect(filter.result(context, result)).to be(result)
    end

    it "returns the result when the builder is not found in the store" do
      filter = make_filter(key: "banned_names")
      allow(store).to receive(:fetch).with("banned_names").and_return(nil)
      result = make_result("hero")
      expect(filter.result(context, result)).to be(result)
    end
  end
end
