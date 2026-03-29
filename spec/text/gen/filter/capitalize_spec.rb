# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Capitalize do
  let(:context) { nil }

  def make_filter(key: nil, depth: nil)
    described_class.new({ "type" => "capitalize", "key" => key }.compact, depth)
  end

  def make_result(text)
    Text::Gen::Result.new(text:, type: :test)
  end

  describe "#result" do
    it "capitalizes the first non-whitespace character" do
      filter = make_filter
      result = filter.result(context, make_result("hello world"))
      expect(result.text).to eq("Hello world")
    end

    it "only capitalizes the first character, not entire string" do
      filter = make_filter
      result = filter.result(context, make_result("hello world"))
      expect(result.text).to eq("Hello world")
    end

    it "with key 'force', uses String#capitalize (first char up, rest down)" do
      filter = make_filter(key: "force")
      result = filter.result(context, make_result("hELLO WORLD"))
      expect(result.text).to eq("Hello world")
    end

    it "returns the same result object when text is already capitalized" do
      filter = make_filter
      original = make_result("Hello world")
      result = filter.result(context, original)
      expect(result).to be(original)
    end

    it "handles text starting with whitespace by capitalizing first non-space char" do
      filter = make_filter
      result = filter.result(context, make_result("  hello"))
      expect(result.text).to eq("  Hello")
    end

    it "returns a new Result with component_key type when text changes" do
      filter = make_filter
      original = make_result("hello")
      result = filter.result(context, original)
      expect(result).not_to be(original)
      expect(result.type).to eq("function:capitalize")
    end

    context "depth-restricted behavior" do
      def make_ctx(depth)
        double("context", depth:)
      end

      it "applies at the depth where it was defined" do
        filter = make_filter(depth: 1)
        result = filter.result(make_ctx(1), make_result("hello world"))
        expect(result.text).to eq("Hello world")
      end

      it "skips at a shallower depth than defined" do
        filter = make_filter(depth: 1)
        original = make_result("hello world")
        result = filter.result(make_ctx(0), original)
        expect(result).to be(original)
      end

      it "skips at a deeper depth than defined" do
        filter = make_filter(depth: 1)
        original = make_result("hello world")
        result = filter.result(make_ctx(2), original)
        expect(result).to be(original)
      end

      it "applies at all depths when no depth is defined" do
        filter = make_filter
        expect(filter.result(make_ctx(0), make_result("hello")).text).to eq("Hello")
        expect(filter.result(make_ctx(1), make_result("hello")).text).to eq("Hello")
        expect(filter.result(make_ctx(3), make_result("hello")).text).to eq("Hello")
      end
    end
  end
end
