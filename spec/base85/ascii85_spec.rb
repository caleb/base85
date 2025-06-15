# frozen_string_literal: true

ASCII85_NOT_MULTIPLE_OF_4_RESULTS = ["<~@/~>", "<~@:9~>", "<~@:<R~>"].freeze
ASCII85_BINARY_STR = (0..32).to_a.pack("C*").freeze
ASCII85_BINARY_ENCODED = "<~!!*-'\"9eu7#RLhG$k3[W&.oNg'GVB\"(`=52*$$(B+9~>"
ASCII85_ZERO_ABBR = {
  "\0" * 1 => "<~!!~>", # no abbreviation
  "\0" * 2 => "<~!!!~>", # no abbreviation
  "\0" * 3 => "<~!!!!~>", # no abbreviation
  "\0" * 4 => "<~z~>",
  "\0" * 5 => "<~z!!~>",
  "A\0\0\0\0" => "<~5l^lb!!~>" # no abbreviation
}.freeze

module Base85
  RSpec.describe Ascii85 do
    describe ".encode" do
      it "encodes a simple string" do
        expect(Ascii85.encode("0123")).to eq("<~0JP==~>")
      end

      it "encodes a long string" do
        data = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/*-+=(){}[]'$%,.;:!?<>"
        expect(Ascii85.encode(data)).to eq("<~@:E_WAS,RgBkhF\"D/O92EH6,BF`qtRH$VbC6UX@47n?3D92&&T:Ja" \
                                           "nd;cHat='/U/0JP==1c70M3&rWA/Lrt4.=6JI>pgmD/1s\"F+[8(Q~>")
      end

      it "encodes a string which length is not multiple of 4" do
        data = +""
        3.times do |i|
          data << "a"
          expect(Ascii85.encode(data)).to eq(ASCII85_NOT_MULTIPLE_OF_4_RESULTS[i])
        end
      end

      it "encodes a binary string" do
        expect(Ascii85.encode(ASCII85_BINARY_STR)).to eq(ASCII85_BINARY_ENCODED)
      end

      it "encodes zero characters with abbreviation" do
        ASCII85_ZERO_ABBR.each do |input, output|
          expect(Ascii85.encode(input)).to eq(output)
        end
      end
    end

    describe ".decode" do
      it "decodes a simple string" do
        expect(Ascii85.decode("<~0JP==~>")).to eq("0123")
      end

      it "decodes a long string" do
        data = "<~@:E_WAS,RgBkhF\"D/O92EH6,BF`qtRH$VbC6UX@47n?3D92&&T:Ja" \
               "nd;cHat='/U/0JP==1c70M3&rWA/Lrt4.=6JI>pgmD/1s\"F+[8(Q~>"
        expect(Ascii85.decode(data)).to eq("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOP" \
                                           "QRSTUVWXYZ0123456789/*-+=(){}[]'$%,.;:!?<>")
      end

      it "decodes a string which length is not multiple of 4" do
        expected_result = +"a"
        ASCII85_NOT_MULTIPLE_OF_4_RESULTS.each do |data|
          expect(Ascii85.decode(data)).to eq(expected_result)
          expected_result << "a"
        end
      end

      it "decodes an encoded binary string" do
        expect(Ascii85.decode(ASCII85_BINARY_ENCODED)).to eq(ASCII85_BINARY_STR)
      end

      it "decodes zero characters with abbreviation" do
        ASCII85_ZERO_ABBR.each do |output, input|
          expect(Ascii85.decode(input)).to eq(output)
        end
      end

      it "decodes a string without markers" do
        expect(Ascii85.decode(ASCII85_BINARY_ENCODED[2...-2])).to eq(ASCII85_BINARY_STR)
      end

      it "raises on unknown character" do
        expect { Ascii85.decode("<~a~~>") }.to raise_error(DecodeError)
      end

      it "raises on invalid tuple" do
        expect { Ascii85.decode("<~s8W-#~>") }.to raise_error(DecodeError, /tuple/)
      end

      it "raises on z inside a tuple" do
        expect { Ascii85.decode("<~azaaa~>") }.to raise_error(DecodeError)
        expect { Ascii85.decode("<~aaaaz~>") }.to raise_error(DecodeError)
      end
    end
  end
end
