# frozen_string_literal: true

RSpec.describe Text::Gen::Filter do
  let(:meta) do
    {
      "alpha" => %w[one two],
      "beta" => %w[three four]
    }
  end

  describe "selecting items by metadata" do
    it "only compares values if key is a wildcard" do
      expect(Text::Gen::Filter.pass_select?(meta, "*", "two")).to be_truthy
      expect(Text::Gen::Filter.pass_select?(meta, "*", "three")).to be_truthy
      expect(Text::Gen::Filter.pass_select?(meta, "*", "five")).to be_falsey
    end

    it "only compares keys if values is a wildcard" do
      expect(Text::Gen::Filter.pass_select?(meta, "alpha", "*")).to be_truthy
      expect(Text::Gen::Filter.pass_select?(meta, "beta", "*")).to be_truthy
      expect(Text::Gen::Filter.pass_select?(meta, "gamma", "*")).to be_falsey
    end

    it "compares keys and values if both are defined" do
      expect(Text::Gen::Filter.pass_select?(meta, "alpha", "one")).to be_truthy
      expect(Text::Gen::Filter.pass_select?(meta, "beta", "four")).to be_truthy
      expect(Text::Gen::Filter.pass_select?(meta, "alpha", "four")).to be_falsey
      expect(Text::Gen::Filter.pass_select?(meta, "beta", "one")).to be_falsey
    end
  end

  describe "rejecting items by metadata" do
    it "only compares values if key is a wildcard" do
      expect(Text::Gen::Filter.pass_reject?(meta, "*", "two")).to be_falsey
      expect(Text::Gen::Filter.pass_reject?(meta, "*", "three")).to be_falsey
      expect(Text::Gen::Filter.pass_reject?(meta, "*", "five")).to be_truthy
    end

    it "only compares keys if values is a wildcard" do
      expect(Text::Gen::Filter.pass_reject?(meta, "alpha", "*")).to be_falsey
      expect(Text::Gen::Filter.pass_reject?(meta, "beta", "*")).to be_falsey
      expect(Text::Gen::Filter.pass_reject?(meta, "gamma", "*")).to be_truthy
    end

    it "compares keys and values if both are defined" do
      expect(Text::Gen::Filter.pass_reject?(meta, "alpha", "one")).to be_falsey
      expect(Text::Gen::Filter.pass_reject?(meta, "beta", "four")).to be_falsey
      expect(Text::Gen::Filter.pass_reject?(meta, "alpha", "four")).to be_truthy
      expect(Text::Gen::Filter.pass_reject?(meta, "beta", "one")).to be_truthy
    end
  end
end
