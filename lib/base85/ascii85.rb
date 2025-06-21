# frozen_string_literal: true

module Base85
  # Ascii85 base85 encoding. This encoding uses +!+ to +u+ ASCII characters to encode data. +z+ is used to represent
  # 32-bit 0 value. The encoded string is surrounded by +<~+ and +~>+ markers.
  # @author sd77
  module Ascii85
    extend ModuleMethods

    # ASCII value for character +!+
    BASE_ASCII_VALUE = "!".ord

    # ASCII85 start marker
    START_MARKER = "<~"
    # ASCII85 end marker
    END_MARKER = "~>"

    # Encode a value (0..84 integer) to a Ascii85 character
    # @param [Integer] value
    # @return [String]
    def self.encode_value(value)
      (BASE_ASCII_VALUE + value).chr
    end

    # @private
    # Encode a single word. Handle special 'z' character
    # @see ModuleMethods#encode_word
    def self.encode_word(word, byte_count: 4)
      return "z" if word.zero? && (byte_count == 4)

      super
    end

    # Encode data using Ascii85 encoding
    # @param [String] data
    # @return [String] encoded data, surrounded by +<~+ and +~>+ markers
    def self.encode(data)
      "#{START_MARKER}#{super}#{END_MARKER}"
    end

    # Decode a character from Ascii85 and give its index in alphabet
    # @param [String] char a acharacter from Ascii85 alphabet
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
    # @param [String] data Encoded string, may be prefixed by +<~+ and suffixed by +~>+
    # @return [String] Decoded data
    # @raise [DecodeError] unknown character or invalid tuple
    def self.decode(data)
      start = data.start_with?(START_MARKER) ? 2 : 0
      stop = data.end_with?(END_MARKER) ? -3 : -1
      super(data[start..stop])
    end

    # Handle special character 'z' when decoding, replacing it with 4 null bytes.
    # @param [String] character current character
    # @param [Integer] index character index in 4-tuple
    # @param [String] result result string to update, if needed
    # @return [Boolean] +true+ when +character+ is +z+, +false+ otherwidre
    # @raise [DecodeError] +z+ is in the middle of a 4-tuple
    def self.special_character?(character, index, result)
      return false unless character == "z"
      raise DecodeError, "'z' cannot be in the middle of a tuple" if index.positive?

      result << "\0\0\0\0"
      true
    end
  end
end
