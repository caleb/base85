# frozen_string_literal: true

RSpec.describe Base85 do
  it "has a version number" do
    expect(Base85::VERSION).not_to be_nil
  end

  describe ".encode" do
    it "encodes with standard alphabet by default" do
      expect(Base85.encode("0123")).to eq("0JP==")
    end

    it "encodes with standard alphabet" do
      expect(Base85.encode("0123", alphabet: :standard)).to eq("0JP==")
    end

    it "encodes with Z85 alphabet" do
      expect(Base85.encode("0123", alphabet: :z85)).to eq("fFLss")
    end

    it "encodes with RFC1924 alphabet" do
      expect(Base85.encode("0123", alphabet: :rfc1924)).to eq("FflSS")
    end

    it "raises with unknown alphabet" do
      expect { Base85.encode("0123", alphabet: :unknown) }.to raise_error(Base85::UnknownAlphabetError)
    end
  end

  describe ".decode" do
    it "decodes with standard alphabet by default" do
      expect(Base85.decode("0JP==")).to eq("0123")
    end

    it "decodes with standard alphabet" do
      expect(Base85.decode("0JP==", alphabet: :standard)).to eq("0123")
    end

    it "decodes with Z85 alphabet" do
      expect(Base85.decode("fFLss", alphabet: :z85)).to eq("0123")
    end

    it "decodes with RFC1924 alphabet" do
      expect(Base85.decode("FflSS", alphabet: :rfc1924)).to eq("0123")
    end

    it "raises with unknown alphabet" do
      expect { Base85.decode("=====", alphabet: :unknown) }.to raise_error(Base85::UnknownAlphabetError)
    end
  end
end
