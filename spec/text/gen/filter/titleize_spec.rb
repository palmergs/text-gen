# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Titleize do
  let(:context) { nil }

  def make_filter
    described_class.new({ "type" => "titleize" }, nil)
  end

  def make_result(text)
    Text::Gen::Result.new(text:, type: :test)
  end

  describe "#result" do
    it "capitalizes the first letter of each word" do
      result = make_filter.result(context, make_result("sword of fire"))
      expect(result.text).to eq("Sword of Fire")
    end

    it "skips common words in the middle (a, an, the, and, etc.)" do
      result = make_filter.result(context, make_result("the sword and the stone"))
      expect(result.text).to eq("The Sword and the Stone")
    end

    it "always capitalizes the first word even if it is a skip word" do
      result = make_filter.result(context, make_result("a tale of two cities"))
      expect(result.text).to eq("A Tale of Two Cities")
    end

    it "skips: a an and as at but by for if in of on or the to v via vs" do
      result = make_filter.result(context, make_result("beauty and the beast"))
      expect(result.text).to eq("Beauty and the Beast")
    end

    it "returns the same result object when text is unchanged" do
      filter = make_filter
      original = make_result("The Great Sword")
      expect(filter.result(context, original)).to be(original)
    end

    it "returns a new Result with component_key type when text changes" do
      filter = make_filter
      original = make_result("the great sword")
      result = filter.result(context, original)
      expect(result).not_to be(original)
      expect(result.type).to eq("function:titleize")
    end
  end
end
