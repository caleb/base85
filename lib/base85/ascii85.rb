# frozen_string_literal: true

module Base85
  # Ascii85 base85 encoding. This encoding uses '!' to 'u' ASCII characters to encode data. 'z' is used to represent
  # 32-bit 0 value. The encoded string is surrounded by +<~+ and +~>+ markers.
  # @author sd77
  module Ascii85
    extend ModuleMethods

    # ASCII value for character '!'
    BASE_ASCII_VALUE = "!".ord
    # Ascii85 defines "z" as a special character
    SPECIAL_Z = true

    # Encode a value (0..84 integer) to a standard base85 character
    # @param [Integer] value
    # @return [String]
    def self.encode_value(value)
      (BASE_ASCII_VALUE + value).chr
    end

    # Encode data using Ascii85 encoding
    # @param [String] data
    # @return [String] encoded data, surrounded by +<~+ and +~>+ markers
    def self.encode(data)
      "<~#{super}~>"
    end

    # Decode a character from standard base85 and give its index in alphabet
    # @param [String] char a acharacter from base85 alphabet
    # @return [Integer] index of this character in alphabet
    # @raise DecodeError +char+ is not known in alphabet
    def self.decode_char(char)
      case char
      when "!".."u" # rubocop:disable Lint/MixedCaseRange
        char.ord - BASE_ASCII_VALUE
      else
        raise DecodeError, "unknown character '#{char}'"
      end
    end

    # Decode data using Ascii85 encoding
    # @param [String] data Encoded string, may be prefixed by +<~+ and suffixed bu +~>+
    # @return [String] Decoded data
    # @raise [DecodeError] unknown character or invalid tuple
    def self.decode(data)
      start = data.start_with?("<~") ? 2 : 0
      stop = data.end_with?("~>") ? -3 : -1
      super(data[start..stop])
    end
  end
end
