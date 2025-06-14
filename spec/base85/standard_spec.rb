# frozen_string_literal: true

NOT_MULTIPLE_OF_4_RESULTS = ["@/", "@:9", "@:<R"].freeze
BINARY_STR = (0..32).to_a.pack("C*").freeze
BINARY_ENCODED = "!!*-'\"9eu7#RLhG$k3[W&.oNg'GVB\"(`=52*$$(B+9"

module Base85
  RSpec.describe Standard do
    describe ".encode" do
      it "encodes a simple string" do
        expect(Standard.encode("0123")).to eq("0JP==")
      end

      it "encodes a long string" do
        data = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/*-+=(){}[]'$%,.;:!?<>"
        expect(Standard.encode(data)).to eq("@:E_WAS,RgBkhF\"D/O92EH6,BF`qtRH$VbC6UX@47n?3D92&&T:Ja" \
                                            "nd;cHat='/U/0JP==1c70M3&rWA/Lrt4.=6JI>pgmD/1s\"F+[8(Q")
      end

      it "encodes a string which length is not multiple of 4" do
        data = +""
        3.times do |i|
          data << "a"
          expect(Standard.encode(data)).to eq(NOT_MULTIPLE_OF_4_RESULTS[i])
        end
      end

      it "encodes a binary string" do
        expect(Standard.encode(BINARY_STR)).to eq(BINARY_ENCODED)
      end
    end

    describe ".decode" do
      it "decodes a simple string" do
        expect(Standard.decode("0JP==")).to eq("0123")
      end

      it "decodes a long string" do
        data = "@:E_WAS,RgBkhF\"D/O92EH6,BF`qtRH$VbC6UX@47n?3D92&&T:Ja" \
               "nd;cHat='/U/0JP==1c70M3&rWA/Lrt4.=6JI>pgmD/1s\"F+[8(Q"
        expect(Standard.decode(data)).to eq("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOP" \
                                            "QRSTUVWXYZ0123456789/*-+=(){}[]'$%,.;:!?<>")
      end

      it "decodes a string which length is not multiple of 4" do
        expected_result = +"a"
        NOT_MULTIPLE_OF_4_RESULTS.each do |data|
          expect(Standard.decode(data)).to eq(expected_result)
          expected_result << "a"
        end
      end

      it "decodes an encoded binary string" do
        expect(Standard.decode(BINARY_ENCODED)).to eq(BINARY_STR)
      end
    end
  end
end
