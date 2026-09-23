# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Distinct do
  def make_filter(key: "hero")
    described_class.new({ "type" => "distinct", "key" => key }, nil)
  end

  def make_result(text)
    Text::Gen::Result.new(text:, type: :test)
  end

  def make_context(remembered_results = [], key: "hero")
    instance_double(
      Text::Gen::Context,
      remembered: remembered_results,
      current_key: key,
      current_key_without_category: key.split(">")&.last)
  end

  describe "#result" do
    it "returns the result when the text has not been seen before" do
      filter = make_filter
      context = make_context([])
      result = make_result("Aragorn")
      expect(filter.result(context, result)).to be(result)
    end

    it "returns nil when the text was already remembered" do
      filter = make_filter
      previous = make_result("Aragorn")
      context = make_context([previous])
      result = make_result("Aragorn")
      expect(filter.result(context, result)).to be_nil
    end

    it "returns nil when text without category was already remembered" do
      filter = make_filter
      previous = make_result("Aragorn")
      context = make_context([previous], key: "category>hero")
      result = make_result("Aragorn")
      expect(filter.result(context, result)).to be_nil
    end

    it "allows a different text even when other results have been remembered" do
      filter = make_filter
      context = make_context([make_result("Aragorn"), make_result("Legolas")])
      result = make_result("Gimli")
      expect(filter.result(context, result)).to be(result)
    end
  end
end
