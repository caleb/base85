# frozen_string_literal: true

Z85_NOT_MULTIPLE_OF_4_RESULTS = %w[ve vpo vprN].freeze
Z85_BINARY_STR = (0..32).to_a.pack("C*").freeze
Z85_BINARY_ENCODED = "009c61o!#m2NH?C3>iWS5d]J*6CRx17-skh9337xao"

module Base85
  RSpec.describe Z85 do
    describe ".encode" do
      it "encodes a simple string" do
        expect(Z85.encode("0123")).to eq("fFLss")
      end

      it "encodes a long string" do
        data = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/*-+=(){}[]'$%,.;:!?<>"
        expect(Z85.encode(data)).to eq("vpA.SwObN*x>?B1zeKohADlbxB-}$ND3R+ylQTvjm[uizoh55PpF:" \
                                       "[^q=D:$s6eQefFLssg=mfIi5@SweH@$jdslFEt{*)zeg%1BaWn7M")
      end

      it "encodes a string which length is not multiple of 4" do
        data = +""
        3.times do |i|
          data << "a"
          expect(Z85.encode(data)).to eq(Z85_NOT_MULTIPLE_OF_4_RESULTS[i])
        end
      end

      it "encodes a binary string" do
        expect(Z85.encode(Z85_BINARY_STR)).to eq(Z85_BINARY_ENCODED)
      end
    end

    describe ".decode" do
      it "decodes a simple string" do
        expect(Z85.decode("fFLss")).to eq("0123")
      end

      it "decodes a long string" do
        data = "vpA.SwObN*x>?B1zeKohADlbxB-}$ND3R+ylQTvjm[uizoh55PpF:" \
               "[^q=D:$s6eQefFLssg=mfIi5@SweH@$jdslFEt{*)zeg%1BaWn7M"
        expect(Z85.decode(data)).to eq("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOP" \
                                       "QRSTUVWXYZ0123456789/*-+=(){}[]'$%,.;:!?<>")
      end

      it "decodes a string which length is not multiple of 4" do
        expected_result = +"a"
        Z85_NOT_MULTIPLE_OF_4_RESULTS.each do |data|
          expect(Z85.decode(data)).to eq(expected_result)
          expected_result << "a"
        end
      end

      it "decodes an encoded binary string" do
        expect(Z85.decode(Z85_BINARY_ENCODED)).to eq(Z85_BINARY_STR)
      end

      it "decodes full alphabet" do
        expected_str = ["000998620fc799431f859a242f439b053f019be64ebf9cc75e7d9da86e3b9e897df99f6a8db7a04b9d75a" \
                        "12cad33a20dbcf1a2eeccafa3cfdc6da4b0ec2ba591fbe9a672"].pack("H*").force_encoding("UTF-8")
        expect(Z85.decode(Z85::ALPHABET)).to eq(expected_str)
      end

      it "raises on unknown character" do
        expect { Z85.decode("a~") }.to raise_error(DecodeError)
      end

      it "raises on invalid tuple" do
        expect { Z85.decode("%nSc1") }.to raise_error(DecodeError, /tuple/)
      end
    end
  end
end
