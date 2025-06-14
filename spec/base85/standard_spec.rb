# frozen_string_literal: true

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
    end
  end
end
