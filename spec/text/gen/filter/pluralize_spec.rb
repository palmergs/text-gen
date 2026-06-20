# frozen_string_literal: true

RSpec.describe Text::Gen::Filter::Pluralize do
  let(:context) { nil }

  def make_filter
    described_class.new({ "type" => "pluralize" }, nil)
  end

  def make_filter_sub(key, value)
    described_class.new({ "type" => "pluralize", "key" => key, "value" => value }, nil)
  end

  def make_result(text, multiplier: 1)
    Text::Gen::Result.new(text:, type: :test, multiplier:)
  end

  describe "#result" do
    context "when multiplier > 1" do
      it "pluralizes a regular noun" do
        result = make_filter.result(context, make_result("2 sword", multiplier: 2))
        expect(result.text).to eq("2 swords")
      end

      it "pluralizes -y words to -ies" do
        result = make_filter.result(context, make_result("3 berry", multiplier: 3))
        expect(result.text).to eq("3 berries")
      end

      it "pluralizes -s words with -es" do
        result = make_filter.result(context, make_result("2 boss", multiplier: 2))
        expect(result.text).to eq("2 bosses")
      end

      it "pluralizes -ch words with -es" do
        result = make_filter.result(context, make_result("2 torch", multiplier: 2))
        expect(result.text).to eq("2 torches")
      end

      it "handles exception: foot -> feet" do
        result = make_filter.result(context, make_result("2 foot", multiplier: 2))
        expect(result.text).to eq("2 feet")
      end

      it "handles exception: child -> children" do
        result = make_filter.result(context, make_result("3 child", multiplier: 3))
        expect(result.text).to eq("3 children")
      end

      it "handles exception: dwarf -> dwarves" do
        result = make_filter.result(context, make_result("4 dwarf", multiplier: 4))
        expect(result.text).to eq("4 dwarves")
      end

      it "handles exception: elf -> elves" do
        result = make_filter.result(context, make_result("2 elf", multiplier: 2))
        expect(result.text).to eq("2 elves")
      end

      it "handles exception: die -> dice" do
        result = make_filter.result(context, make_result("6 die", multiplier: 6))
        expect(result.text).to eq("6 dice")
      end

      it "preserves trailing punctuation" do
        result = make_filter.result(context, make_result("2 sword.", multiplier: 2))
        expect(result.text).to eq("2 swords.")
      end
    end

    context "when multiplier is 1" do
      it "parses the number from the text to determine pluralization" do
        result = make_filter.result(context, make_result("3 coin"))
        expect(result.text).to eq("3 coins")
      end

      it "does not pluralize when text number is 1" do
        original = make_result("1 sword")
        result = make_filter.result(context, original)
        expect(result).to be(original)
      end

      it "does not pluralize single-word text" do
        original = make_result("sword")
        result = make_filter.result(context, original)
        expect(result).to be(original)
      end

      it "uses SINGLE words (a, an, the) as singular indicators" do
        original = make_result("a sword")
        result = make_filter.result(context, original)
        expect(result).to be(original)
      end
    end

    context "when only key is given" do
      def make_result_with_component(full_text, component_text, component_type, multiplier: 1)
        parts = full_text.split(component_text, 2)
        segments = []
        segments << Text::Gen::Result.new(text: parts[0], type: :constant, multiplier: 1) unless parts[0].empty?
        segments << Text::Gen::Result.new(text: component_text, type: component_type, multiplier: 1)
        unless parts[1] && parts[1].empty?
          segments << Text::Gen::Result.new(text: parts[1], type: :constant,
                                            multiplier: 1)
        end
        Text::Gen::Result.merge(segments, multiplier:, separator: "", type: :sequence)
      end

      let(:filter) { described_class.new({ "type" => "pluralize", "key" => "heraldry-component" }, nil) }

      it "pluralizes the last word of the named component, not the last word of the full text" do
        result = make_result_with_component("5 torteaux azure", "torteaux", "heraldry-component", multiplier: 5)
        output = filter.result(context, result)
        expect(output.text).to eq("5 torteauxes azure")
      end

      it "works when the component text is multi-word" do
        result = make_result_with_component("5 dark torteaux azure", "dark torteaux", "heraldry-component", multiplier: 5)
        output = filter.result(context, result)
        expect(output.text).to eq("5 dark torteauxes azure")
      end

      it "preserves trailing punctuation on the component word" do
        result = make_result_with_component("5 torteaux.", "torteaux", "heraldry-component", multiplier: 5)
        output = filter.result(context, result)
        expect(output.text).to eq("5 torteauxes.")
      end

      it "does not pluralize when singular" do
        original = make_result_with_component("1 torteaux azure", "torteaux", "heraldry-component")
        output = filter.result(context, original)
        expect(output).to be(original)
      end

      it "returns unchanged when component key is not found" do
        original = Text::Gen::Result.new(text: "5 torteaux azure", type: :sequence, multiplier: 5)
        output = filter.result(context, original)
        expect(output).to be(original)
      end
    end

    context "when key and value are given" do
      it "substitutes key for value when plural via multiplier" do
        filter = make_filter_sub("torteaux", "tourteauxes")
        result = filter.result(context, make_result("5 torteaux", multiplier: 5))
        expect(result.text).to eq("5 tourteauxes")
      end

      it "substitutes key for value when plural via text number" do
        filter = make_filter_sub("torteaux", "tourteauxes")
        result = filter.result(context, make_result("5 torteaux"))
        expect(result.text).to eq("5 tourteauxes")
      end

      it "is case insensitive" do
        filter = make_filter_sub("torteaux", "tourteauxes")
        result = filter.result(context, make_result("5 Torteaux", multiplier: 5))
        expect(result.text).to eq("5 tourteauxes")
      end

      it "preserves trailing punctuation" do
        filter = make_filter_sub("torteaux", "tourteauxes")
        result = filter.result(context, make_result("5 torteaux.", multiplier: 5))
        expect(result.text).to eq("5 tourteauxes.")
      end

      it "does not substitute when singular" do
        filter = make_filter_sub("torteaux", "tourteauxes")
        original = make_result("1 torteaux")
        result = filter.result(context, original)
        expect(result).to be(original)
      end
    end

    it "returns a new Result with component_key type when text changes" do
      filter = make_filter
      original = make_result("2 coin", multiplier: 2)
      result = filter.result(context, original)
      expect(result).not_to be(original)
      expect(result.type).to eq("fn(pluralize)")
    end
  end
end
