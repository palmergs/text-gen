# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Swap do
  let(:context) { nil }

  def make_filter(key: nil, value: nil)
    described_class.new({ "type" => "swap", "key" => key, "value" => value }.compact, nil)
  end

  def make_result(text)
    Text::Gen::Result.new(text:, type: :test)
  end

  describe "#result" do
    context "with key 'digit'" do
      it "converts digit characters to words" do
        filter = make_filter(key: "_digit_")
        result = filter.result(context, make_result("roll 3 dice"))
        expect(result.text).to eq("roll three dice")
      end

      it "converts 1 to one" do
        filter = make_filter(key: "_digit_")
        result = filter.result(context, make_result("1 sword"))
        expect(result.text).to eq("one sword")
      end

      it "converts multiple digits in a string" do
        filter = make_filter(key: "_digit_")
        result = filter.result(context, make_result("1 potion and 2 swords"))
        expect(result.text).to eq("one potion and two swords")
      end

      it "leaves non-digit words unchanged" do
        filter = make_filter(key: "_digit_")
        result = filter.result(context, make_result("ten swords"))
        expect(result.text).to eq("ten swords")
      end
    end

    context "with key and value for word substitution" do
      it "swaps a matching word with the given value" do
        filter = make_filter(key: "cat", value: "dog")
        result = filter.result(context, make_result("my cat is here"))
        expect(result.text).to eq("my dog is here")
      end

      it "returns the same result when no word matches" do
        filter = make_filter(key: "cat", value: "dog")
        original = make_result("my fish is here")
        result = filter.result(context, original)
        expect(result).to be(original)
      end
    end

    it "returns a new Result with component_key type when text changes" do
      filter = make_filter(key: "_digit_")
      original = make_result("2 swords")
      result = filter.result(context, original)
      expect(result).not_to be(original)
      expect(result.type).to eq("fn(swap:_digit_)")
    end
  end
end
