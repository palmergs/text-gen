# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Upcase do
  let(:context) { nil }

  def make_filter
    described_class.new({ "type" => "upcase" }, nil)
  end

  def make_result(text)
    Text::Gen::Result.new(text:, type: :test)
  end

  describe "#result" do
    it "converts text to uppercase" do
      result = make_filter.result(context, make_result("hello world"))
      expect(result.text).to eq("HELLO WORLD")
    end

    it "returns the same result object when already uppercase" do
      filter = make_filter
      original = make_result("HELLO WORLD")
      expect(filter.result(context, original)).to be(original)
    end

    it "returns a new Result with component_key type when text changes" do
      filter = make_filter
      original = make_result("hello")
      result = filter.result(context, original)
      expect(result).not_to be(original)
      expect(result.type).to eq("function:upcase")
    end
  end
end
