# frozen_string_literal: true

require "stringio"
require "base85/cli"

PLAIN = {
  short: "This is a short input123",
  long: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vivamus interdum augue at tellus tempus iaculis. " \
        "Suspendisse pulvinar semper tellus a auctor. Etiam laoreet lacus magna, sed scelerisque diam dapibus vitae."
}.freeze

ENCODED = {
  short: {
    standard: "<+oue+DGm>@3BW)DfTqBBl7m4F>5O,",
    ascii85: "<~<+oue+DGm>@3BW)DfTqBBl7m4F>5O,~>",
    z85: "ra]#!azC)tvixS8z/P}xx(m)jBtkKb",
    rfc1924: "RA^~)AZc?TVIXs8Z*p`XX>M?JbTKkB"
  },
  long: {
    standard: "9Q+r_D'3P3F*2=BA8c:&EZfF;F<G\"/ATTIG@rH7+ARfgnFEMUH@:X(kBldcuDJ()'Ch[uD+BE3\"@\n" \
              ";U..+DG_8ATD=(D'380B6@c.@<<W6ASc1*F!,R9D/aW=+DG7oF_kc5/g+)8F)Y].A8-++AKYr7Cj\n" \
              "'N1@<*K3ASlBtEZfI8Ci\"68+CQC$F^oN3E\\8J'FD50#+DbJ)Eb/g(+DbIrF`S[B@:sId/0K\"FA0>\n" \
              "r'ASbpuBle9:AKYMt@;R,t@;opiF`S[KBlmcp/c",
    standard30: "9Q+r_D'3P3F*2=BA8c:&EZfF;F<G\"/\n" \
                "ATTIG@rH7+ARfgnFEMUH@:X(kBldcu\n" \
                "DJ()'Ch[uD+BE3\"@;U..+DG_8ATD=(\n" \
                "D'380B6@c.@<<W6ASc1*F!,R9D/aW=\n" \
                "+DG7oF_kc5/g+)8F)Y].A8-++AKYr7\n" \
                "Cj'N1@<*K3ASlBtEZfI8Ci\"68+CQC$\n" \
                "F^oN3E\\8J'FD50#+DbJ)Eb/g(+DbIr\n" \
                "F`S[B@:sId/0K\"FA0>r'ASbpuBle9:\n" \
                "AKYMt@;R,t@;opiF`S[KBlmcp/c",
    standard0: "9Q+r_D'3P3F*2=BA8c:&EZfF;F<G\"/ATTIG@rH7+ARfgnFEMUH@:X(kBldcuDJ()'Ch[uD+BE3\"@" \
               ";U..+DG_8ATD=(D'380B6@c.@<<W6ASc1*F!,R9D/aW=+DG7oF_kc5/g+)8F)Y].A8-++AKYr7Cj" \
               "'N1@<*K3ASlBtEZfI8Ci\"68+CQC$F^oN3E\\8J'FD50#+DbJ)Eb/g(+DbIrF`S[B@:sId/0K\"FA0>" \
               "r'ASbpuBle9:AKYMt@;R,t@;opiF`S[KBlmcp/c"
  },
  multiline: {
    standard: "<+oue+D\nGm>@3BW)\nDfTqBBl7\nm4F>5O,"
  }
}.freeze

def double_stdin(data)
  $stdin = StringIO.new(data)
  yield
  $stdin = STDIN
end

def cli(*args)
  Base85::CLI.start(args)
end

def data_file(name)
  File.join(__dir__, name)
end

module Base85
  RSpec.describe CLI do
    context "with argument file" do
      it "encodes given file" do
        data = File.read(data_file("encoded_standard_w30.txt"))
        expect { cli("-w", "30", data_file("plain.txt")) }.to output(data).to_stdout
      end

      it "encodes a very lon file" do
        data = File.read(data_file("encoded_ascii85_w0.txt"))
        expect { cli("-w", "0", "-a", "ascii85", data_file("binary.dat")) }.to output(data).to_stdout
      end

      it "decodes given file" do
        data = File.read(data_file("plain.txt"))
        expect { cli("-d", data_file("encoded_standard_w0.txt")) }.to output(data).to_stdout
      end
    end

    context "without argument file" do
      it "encodes data from STDIN" do
        double_stdin(PLAIN[:short]) do
          expect { cli }.to output(ENCODED[:short][:standard]).to_stdout
        end
      end

      it "encodes data and wrap lines of encoded data" do
        double_stdin(PLAIN[:long]) do
          expect { cli }.to output(ENCODED[:long][:standard]).to_stdout
        end
      end

      it "encodes data and wrap lines after given column" do
        double_stdin(PLAIN[:long]) do
          expect { cli("-w", "30") }.to output(ENCODED[:long][:standard30]).to_stdout
        end
      end

      it "encodes data without wrapping lines" do
        double_stdin(PLAIN[:long]) do
          expect { cli("-w", "0") }.to output(ENCODED[:long][:standard0]).to_stdout
        end
      end

      it "decodes data from STDIN" do
        double_stdin(ENCODED[:short][:standard]) do
          expect { cli("-d") }.to output(PLAIN[:short]).to_stdout
        end
      end

      SUPPORTED_ALPHABETS.each do |alphabet|
        it "encodes data from STDIN with #{alphabet} alphabet" do
          double_stdin(PLAIN[:short]) do
            expected = ENCODED[:short][alphabet]
            expect { cli("-a", alphabet.to_s) }.to output(expected).to_stdout
          end
        end

        it "decodes data from STDIN with #{alphabet} alphabet" do
          double_stdin(ENCODED[:short][alphabet]) do
            expect { cli("-d", "-a", alphabet.to_s) }.to output(PLAIN[:short]).to_stdout
          end
        end
      end
    end
  end
end
