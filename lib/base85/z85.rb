# frozen_string_literal: true

module Base85
  # ZeroMQ (Z85) encoding
  module Z85
    extend ModuleMethods

    # Z85 alphabet
    ALPHABET = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-:+=^!/*?&<>()[]{}@%$#"

    # Encode a value (0..84 integer) to a Z85 character
    # @param [Integer] value
    # @return [String]
    def self.encode_value(value)
      ALPHABET[value]
    end

    # Decode a character from Z85 and give its index in alphabet
    # @param [String] char a acharacter from base85 alphabet
    # @return [Integer] index of this character in alphabet
    # @raise DecodeError +char+ is not known in alphabet
    def self.decode_char(char)
      case char
      when "0".."9"
        char.ord - 48
        ALPHABET.index(char)
      when "a".."z"
        char.ord - 87 # - 97 + 10
        ALPHABET.index(char)
      when "A".."Z"
        char.ord - 39 # - 65 + 26
        ALPHABET.index(char)
      when "!", "#".."&", "(".."+", "-".."/", ":", "<".."@", "[", "]", "^", "{".."}"
        ALPHABET.index(char)
      else
        raise DecodeError, "unknown character '#{char}'"
      end
    end
  end
end
