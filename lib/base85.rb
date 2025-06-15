# frozen_string_literal: true

require_relative "base85/version"
require_relative "base85/module_methods"
require_relative "base85/standard"
require_relative "base85/z85"
require_relative "base85/rfc1924"
require_relative "base85/ascii85"

# Provide methods to encode/decode Base85 formatted data
# @author sd77
module Base85
  # Base error for Base85
  class Error < StandardError; end

  # Error while decoding
  class DecodeError < Error; end

  # Unknown alphabet exception
  class UnknownAlphabetError < Error
    # @param [Symbol] name alphabet name
    def initialize(name)
      super
      @name = name
    end

    # @return [String]
    def message
      "Uknown alphabet '#{@name}'"
    end
  end

  # Supported Base85 alphabets
  SUPPORTED_ALPHABETS = %i[standard ascii85 z85 rfc1924].freeze

  # Encode +data+ using given +alphabet+
  # @param [String] data data to encode
  # @param [:standard,:ascii85,:z85,:rfc1924] alphabet alphabet to use to encode
  # @return [String] encoded string
  def self.encode(data, alphabet: :standard)
    case alphabet
    when :standard
      Standard.encode(data)
    when :ascii85
      Ascii85.encode(data)
    when :z85
      Z85.encode(data)
    when :rfc1924
      Rfc1924.encode(data)
    else
      raise UnknownAlphabetError.new(alphabet)
    end
  end

  # Decode +data+ using given +alphabet+
  # @param [String] data data to decode
  # @param [:standard,:ascii85,:z85,:rfc1924] alphabet alphabet to use to decode
  # @return [String] decoded string
  def self.decode(data, alphabet: :standard)
    case alphabet
    when :standard
      Standard.decode(data)
    when :ascii85
      Ascii85.decode(data)
    when :z85
      Z85.decode(data)
    when :rfc1924
      Rfc1924.decode(data)
    else
      raise UnknownAlphabetError.new(alphabet)
    end
  end
end
