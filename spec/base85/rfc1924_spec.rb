# frozen_string_literal: true

RFC1924_NOT_MULTIPLE_OF_4_RESULTS = %w[VE VPO VPRn].freeze
RFC1924_BINARY_STR = (0..32).to_a.pack("C*").freeze
RFC1924_BINARY_ENCODED = "009C61O)~M2nh-c3=Iws5D^j+6crX17#SKH9337XAO"

module Base85
  RSpec.describe Rfc1924 do
    describe ".encode" do
      it "encodes a simple string" do
        expect(Rfc1924.encode("0123")).to eq("FflSS")
      end

      it "encodes a long string" do
        data = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/*-+=(){}[]'$%,.;:!?<>"
        expect(Rfc1924.encode(data)).to eq("VPa!sWoBn+X=-b1ZEkOHadLBXb#`}nd3r%YLqtVJM@UIZOH55pPf$" \
                                           "@(Q&d$}S6EqEFflSSG&MFiI5{sWEh{}JDSLfeT_+?ZEG|1bAwN7m")
      end

      it "encodes a string which length is not multiple of 4" do
        data = +""
        3.times do |i|
          data << "a"
          expect(Rfc1924.encode(data)).to eq(RFC1924_NOT_MULTIPLE_OF_4_RESULTS[i])
        end
      end

      it "encodes a binary string" do
        expect(Rfc1924.encode(RFC1924_BINARY_STR)).to eq(RFC1924_BINARY_ENCODED)
      end
    end

    describe ".decode" do
      it "decodes a simple string" do
        expect(Rfc1924.decode("FflSS")).to eq("0123")
      end

      it "decodes a long string" do
        data = "VPa!sWoBn+X=-b1ZEkOHadLBXb#`}nd3r%YLqtVJM@UIZOH55pPf$" \
               "@(Q&d$}S6EqEFflSSG&MFiI5{sWEh{}JDSLfeT_+?ZEG|1bAwN7m"
        expect(Rfc1924.decode(data)).to eq("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOP" \
                                           "QRSTUVWXYZ0123456789/*-+=(){}[]'$%,.;:!?<>")
      end

      it "decodes a string which length is not multiple of 4" do
        expected_result = +"a"
        RFC1924_NOT_MULTIPLE_OF_4_RESULTS.each do |data|
          expect(Rfc1924.decode(data)).to eq(expected_result)
          expected_result << "a"
        end
      end

      it "decodes an encoded binary string" do
        expect(Rfc1924.decode(RFC1924_BINARY_ENCODED)).to eq(RFC1924_BINARY_STR)
      end

      it "decodes full alphabet" do
        expected_str = ["000998620fc799431f859a242f439b053f019be64ebf9cc75e7d9da86e3b9e897df99f6a8db7a04b9d75a" \
                        "12cad33a20dbcf1a2eeccafa3cfdc6da4b0ec2ba591fbe9a672"].pack("H*").force_encoding("UTF-8")
        expect(Rfc1924.decode(Rfc1924::ALPHABET)).to eq(expected_str)
      end

      it "raises on unknown character" do
        expect { Rfc1924.decode("a'") }.to raise_error(DecodeError)
      end

      it "raises on invalid tuple" do
        expect { Rfc1924.decode("|NsC1") }.to raise_error(DecodeError, /tuple/)
      end
    end
  end
end
