# frozen_string_literal: true

module Base85
  # Standard base85 encoding. This encoding uses '!' to 'u' ASCII characters to encode data.
  # @author sd77
  module Standard
    extend ModuleMethods

    # ASCII value for character '!'
    BASE_ASCII_VALUE = "!".ord

    # Encode a value (0..84 integer) to a standard base85 character
    # @param [Integer] value
    # @return [String]
    def self.encode_value(value)
      (BASE_ASCII_VALUE + value).chr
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
  end
end
