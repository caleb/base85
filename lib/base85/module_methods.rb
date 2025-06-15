# frozen_string_literal: true

module Base85
  # Module handling common module methods to all encodings
  # @author sd77
  module ModuleMethods
    # @private
    LUT = (0..4).map { |count| 85**(4 - count) }.freeze

    # @private
    # Encode a single word
    # @param [Integer] word
    # @param [Integer] byte_count byte count of word. Must be in range 1..4
    def encode_word(word, byte_count: 4)
      return "z" if const_defined?(:SPECIAL_Z) && word.zero? && (byte_count == 4)

      encoded = "~" * 5
      5.times do |i|
        word, r = word.divmod(85)
        encoded[-i - 1] = encode_value(r)
      end
      encoded[..byte_count]
    end

    # Encode data in base85
    # @param [String] data data to encode
    # @return [String] base85 encoded string
    def encode(data)
      result = +""
      data.unpack("N*").each do |word|
        result << encode_word(word)
      end

      last_count = data.length % 4
      return result if last_count.zero?

      last_chars =  data[-last_count..] << ("\x00" * (4 - last_count))
      result << encode_word(last_chars.unpack1("N"), byte_count: last_count)
    end

    # Decode data from base85
    # @param [String] data base85 encoded data
    # @return [String] decoded data
    # @raise [DecodeError] unknown character or invalid tuple
    def decode(data)
      result = +""
      word = 0
      count = 0
      data.each_char do |c|
        if c == "z" && const_defined?(:SPECIAL_Z)
          raise DecodeError, "'z' cannot be in the middle of a tuple" if count.positive?

          result << "\0\0\0\0"
          next
        end

        idx = decode_char(c)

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

      return result if count.zero?

      count -= 1
      word += LUT[count]
      result << ((word >> 24) & 0xff).chr if count >= 1
      result << ((word >> 16) & 0xff).chr if count >= 2
      result << ((word >> 8) & 0xff).chr if count == 3
      result
    end
  end
end
