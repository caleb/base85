# frozen_string_literal: true

module Base85
  # Standard base85 encoding. This encoding uses '!' to 'u' ASCII characters to encode data.
  # @author sd77
  module Standard
    # ASCII value for character '!'
    BASE_ASCII_VALUE = "!".ord
    # @private
    LUT = (0..4).map { |count| 85**(4 - count) }.freeze

    # Encode data using standard base85 encoding
    # @param [String] data
    # @return [String]
    def self.encode(data)
      result = +""
      data.unpack("N*").each do |word|
        encoded = +"xxxxx"
        5.times do |i|
          word, r = word.divmod(85)
          encoded[-i - 1] = (BASE_ASCII_VALUE + r).chr
        end
        result << encoded
      end
      result
    end

    def self.decode(data)
      result = +""
      word = 0
      count = 0
      data.each_char do |c|
        case c
        when "!".."u" # rubocop:disable Lint/MixedCaseRange
          idx = c.ord - BASE_ASCII_VALUE
        else
          raise DecodeError, "unknown character '#{c}'"
        end

        word += idx * LUT[count]
        count += 1

        if (count == 5) && (word > 0xffffffff)
          raise DecodeError, "invalid tuple"
        elsif count == 5
          wordbuf = " " * 4
          3.downto(0) do |i|
            wordbuf.setbyte(i, word & 0xff)
            word >>= 8
          end
          result << wordbuf
          count = 0
          word = 0
        end
      end

      result
    end
  end
end
