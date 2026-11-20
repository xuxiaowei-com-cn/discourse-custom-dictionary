# frozen_string_literal: true

require "rails_helper"

RSpec.describe DiscourseCustomDictionary::Value do
  describe ".normalize" do
    it "keeps string values as strings" do
      expect(described_class.normalize("string", "hello")).to eq("hello")
      expect(described_class.normalize("string", 42)).to eq("42")
    end

    it "parses integer and float numbers" do
      expect(described_class.normalize("number", "42")).to eq(42)
      expect(described_class.normalize("number", "3.5")).to eq(3.5)
      expect(described_class.normalize("number", 7)).to eq(7)
    end

    it "parses booleans" do
      expect(described_class.normalize("boolean", "true")).to be(true)
      expect(described_class.normalize("boolean", "false")).to be(false)
      expect(described_class.normalize("boolean", true)).to be(true)
    end

    it "accepts a JSON array or a comma/newline separated list" do
      expect(described_class.normalize("array", '["a", 2, true]')).to eq(["a", 2, true])
      expect(described_class.normalize("array", "a\nb,c")).to eq(%w[a b c])
    end

    it "parses JSON objects" do
      expect(described_class.normalize("json", '{"limit": 10}')).to eq("limit" => 10)
    end

    it "rejects invalid numbers" do
      expect { described_class.normalize("number", "abc") }.to raise_error(
        DiscourseCustomDictionary::Value::Error,
      ) { |error| expect(error.reason).to eq(:number_invalid) }
    end

    it "rejects nested arrays" do
      expect { described_class.normalize("array", '["a", ["b"]]') }.to raise_error(
        DiscourseCustomDictionary::Value::Error,
      ) { |error| expect(error.reason).to eq(:array_invalid) }
    end
  end
end
