# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Remember do
  def make_filter(key: "hero")
    described_class.new({ "type" => "remember", "key" => key }, nil)
  end

  def make_result(text)
    Text::Gen::Result.new(text:, type: :test)
  end

  def make_context(remembered_results = [])
    instance_double(Text::Gen::Context, remembered: remembered_results)
  end

  describe "#result" do
    it "returns the current result when nothing has been remembered for the key" do
      filter = make_filter
      context = make_context([])
      current = make_result("Aragorn")
      expect(filter.result(context, current)).to be(current)
    end

    it "returns a previously remembered result when one exists" do
      filter = make_filter
      previous = make_result("Legolas")
      context = make_context([previous])
      current = make_result("Aragorn")
      result = filter.result(context, current)
      expect(result).to be(previous)
    end

    it "passes the filter key to context#remembered" do
      filter = make_filter(key: "villain")
      context = instance_double(Text::Gen::Context)
      expect(context).to receive(:remembered).with("villain").and_return([])
      current = make_result("Sauron")
      filter.result(context, current)
    end
  end
end
