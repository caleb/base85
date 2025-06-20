# frozen_string_literal: true

require "optparse"
require_relative "../base85"

module Base85
  # Base85 comman line interface
  # @author sd77
  class CLI
    # Default wrap column count
    DEFAULT_WRAP = 76
    # @private
    #   Max size to read from input at once
    READ_MAX_SIZE = 4096
    # Known alphabet codes for --alphabet option
    ALPHABETS = Base85::SUPPORTED_ALPHABETS.map(&:to_s).freeze

    # Decode (+true+) or encode (+false+)
    # @return [Boolean]
    attr_accessor :decode
    # Alpahbet to use
    # @param alphabet [:standard, :ascii85 :z85 :rfc1924]
    attr_writer :alphabet
    # column count after which output is wrapped
    # @return [Integer]
    attr_accessor :wrap

    # Create a CLI object and parse arguments
    # @param [Array[String]] argv
    # @return [CLI]
    def self.start(argv)
      new.start(argv)
    end

    # @return [self]
    def initialize
      @decode = false
      @alphabet = :standard
      @wrap = DEFAULT_WRAP
    end

    # Alpahbet to use
    # @return [:standard, :ascii85 :z85 :rfc1924]
    def alphabet
      @alphabet.to_sym
    end

    # Parse arguments
    # @param [Array[String]] argv
    # @return [self]
    def start(argv)
      parser = create_option_parser
      parser.parse!(argv)

      abort("---wrap may only be used when encoding") if decode && (wrap != DEFAULT_WRAP)

      if argv.empty?
        process($stdin)
      elsif argv.size == 1
        File.open(argv.shift) do |file|
          process(file)
        end
      else
        parser.abort("Too much operands")
      end

      self
    end

    # Process +input+
    # @param [IO] input
    # @return [void]
    def process(input)
      if decode
        decode_input(input)
      else
        encode_input(input)
      end
    end

    # Encode +input+ and print it to stdout
    # @param [IO] input
    # @return [void]
    def encode_input(input)
      rest = +""
      current_col = handle_ascii85_start
      until input.eof?
        data = rest << input.read(READ_MAX_SIZE)
        mod = data.size % 4
        rest = mod.zero? ? +"" : data.slice!(-mod..)
        current_col = print_wrapped(encode_data(data), current_col)
      end

      encoded_rest = handle_ascii85_end(encode_data(rest))
      print_wrapped(encoded_rest, current_col)
    end

    # @param [String] data
    # @return [String] encoded data
    def encode_data(data)
      encoded = Base85.encode(data, alphabet: alphabet)
      ascii85_remove_markers(encoded)
    end

    # Decode +input+ and print it to stdout
    # @param [IO] input
    # @return [void]
    def decode_input(input)
      rest = +""
      until input.eof?
        data = rest << input.read(READ_MAX_SIZE)
        ascii85_remove_markers(data)
        mod = data.size % 5
        rest = mod.zero? ? +"" : data.slice!(-mod..)
        print decode_data(data)
      end
      print decode_data(rest)
    end

    # @param [String] data
    # @return [String] decoded data
    def decode_data(data)
      Base85.decode(data, alphabet: alphabet)
    end

    private

    def create_option_parser
      OptionParser.new do |parser|
        prepare_banner(parser)
        parser.on("-d", "--decode", "Decode data.") { self.decode = true }
        parser.on("-a", "--alphabet ALPHABET", ALPHABETS,
                  "Alphabet to use: #{ALPHABETS.join(", ")}\n",
                  "(default standard).") { |alphabet| self.alphabet = alphabet }
        parser.on("-w", "--wrap COLS", Integer,
                  "Wrap encoded lines after WRAP characters (default #{DEFAULT_WRAP}).\n",
                  "Use 0 to disable wrapping.") { |cols| self.wrap = cols }
        parser.on("--version", "Output version information and exit.") do
          show_version
          exit
        end
      end
    end

    def prepare_banner(parser)
      parser.banner = "Usage: #{$PROGRAM_NAME} [options] [FILE]\n" \
                      "Encode or decode FILE or standard input to standard output."
      parser.separator ""
      parser.separator "With no FILE, or when FILE is -, read standard input."
      parser.separator ""
      parser.separator "Options:"
    end

    def show_version
      puts "base85 #{Base85::VERSION}"
    end

    def ascii85?
      alphabet == :ascii85
    end

    def ascii85_remove_markers(data)
      return data unless ascii85?

      data.delete_prefix!("<~")
      data.delete_suffix!("~>")
      data
    end

    def handle_ascii85_start
      if ascii85?
        print Ascii85::START_MARKER
        Ascii85::START_MARKER.size
      else
        0
      end
    end

    def handle_ascii85_end(data)
      data << Ascii85::END_MARKER if ascii85?
      data
    end

    def print_wrapped(data, current_col)
      if wrap.zero?
        print data
        return 0
      end

      puts data.slice!(0, wrap - current_col) if (data.size + current_col) > wrap
      puts data.slice!(0, wrap) while data.size > wrap
      print data
      data.size
    end
  end
end
