# frozen_string_literal: true

RSpec.describe Text::Gen::Function::Swapper do
  describe ".swap" do
    it "swaps a word with a value" do
      result = described_class.swap("hello world", "world", "universe")
      expect(result).to eq("hello universe")
    end

    it "swaps multiple occurrences" do
      result = described_class.swap("foo bar foo", "foo", "baz")
      expect(result).to eq("baz bar baz")
    end

    it "returns original string when key is not present" do
      result = described_class.swap("hello world", "", "value")
      expect(result).to eq("hello world")
    end

    it "returns original string when value is not present" do
      result = described_class.swap("hello world", "key", "")
      expect(result).to eq("hello world")
    end

    it "returns original string when key is not found" do
      result = described_class.swap("hello world", "foo", "bar")
      expect(result).to eq("hello world")
    end

    it "swaps digits when key is 'digit'" do
      result = described_class.swap("I have 3 apples and 5 oranges", "digit", nil)
      expect(result).to eq("I have three apples and five oranges")
    end

    it "handles multiple digits" do
      result = described_class.swap("1 2 3 4 5 6 7 8 9", "digit", nil)
      expect(result).to eq("one two three four five six seven eight nine")
    end

    it "preserves non-digit words when swapping digits" do
      result = described_class.swap("Room 7 on floor 3", "digit", nil)
      expect(result).to eq("Room seven on floor three")
    end
  end

  describe ".swap_any" do
    it "swaps when strings match" do
      expect(described_class.swap_any("hello", "hello", "goodbye")).to eq("goodbye")
    end

    it "returns original when strings don't match" do
      expect(described_class.swap_any("hello", "world", "goodbye")).to eq("hello")
    end
  end
end
