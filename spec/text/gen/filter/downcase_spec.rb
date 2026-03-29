# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Downcase do
  let(:context) { nil }

  def make_filter
    described_class.new({ "type" => "downcase" }, nil)
  end

  def make_result(text)
    Text::Gen::Result.new(text:, type: :test)
  end

  describe "#result" do
    it "converts text to lowercase" do
      result = make_filter.result(context, make_result("Hello WORLD"))
      expect(result.text).to eq("hello world")
    end

    it "returns the same result object when already lowercase" do
      filter = make_filter
      original = make_result("hello world")
      expect(filter.result(context, original)).to be(original)
    end

    it "returns a new Result with component_key type when text changes" do
      filter = make_filter
      original = make_result("HELLO")
      result = filter.result(context, original)
      expect(result).not_to be(original)
      expect(result.type).to eq("function:downcase")
    end
  end
end
