# frozen_string_literal: true

module Base85
  # RFC 1924 base85 encoding
  # # @author sd77
  module Rfc1924
    extend ModuleMethods

    # RFC1924 alphabet
    ALPHABET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~"

    # Encode a value (0..84 integer) to a RFC 1924 character
    # @param [Integer] value
    # @return [String]
    def self.encode_value(value)
      ALPHABET[value]
    end

    # Decode a character from RFC 1924 alphabet and give its index in alphabet
    # @param [String] char a acharacter from base85 alphabet
    # @return [Integer] index of this character in alphabet
    # @raise DecodeError +char+ is not known in alphabet
    def self.decode_char(char)
      case char
      when "0".."9"
        char.ord - 48
      when "A".."Z"
        char.ord - 55 # - 65 + 10
      when "a".."z"
        char.ord - 61 # - 97 + 36
      when "!", "#".."&", "(".."+", "-", ";".."@", "^".."`", "{".."~"
        ALPHABET.index(char)
      else
        raise DecodeError, "unknown character '#{char}'"
      end
    end
  end
end
