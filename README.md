[![Gem Version](https://badge.fury.io/rb/base85.svg)](https://badge.fury.io/rb/base85)

# Base85

Base85 is a pure Ruby gem to encode/decode data using Base85 encodings.

It handles mulitple alphabets:

* standard (original) one,
* Ascii85 (Adobe version, very similar to standard one but with start and end markers, and a special 'z' character for 4 null bytes),
* Z85 from [ZeroMQ](https://github.com/zeromq/libzmq),
* [RFC1924](https://www.rfc-editor.org/rfc/rfc1924).

## Installation

Install the gem and add to the application's Gemfile by executing:

    bundle add base85

If bundler is not being used to manage dependencies, install the gem by executing:

    gem install base85

## Usage

To encode a string:

```ruby
require "base85"

# Use standard alphabet
Base85.encode("test1")  #=> "FCfN80`"
Base85.encode("test1", alphabet: :standard)  #=> "FCfN80`"

# Use Ascii85 alphabet
Base85.encode("test1", alphabet: :ascii85)  #=> "<~FCfN80`~>"

# Use Z85 alphabet
Base85.encode("test1", alphabet: :z85)  #=> "By/Jnf-"

# Use RFC1924 alphabet
Base85.encode("test1", alphabet: :rfc1924)  #=> "bY*jNF#"
```

To decode a string:

```ruby
require "base85"

# Use standard alphabet
Base85.decode("ASu!rA7]9")  #=> "encoded"
Base85.decode("ASu!rA7]9", alphabet: :standard)  #=> "encoded"

# Use Ascii85 alphabet
Base85.decode("<~ASu!rA7]9~>", alphabet: :ascii85)  #=> "encoded"
# Special z character
Base85.decode("<~z~>", alphabet: :ascii85)  #=> "\u0000\u0000\u0000\u0000"
# Also accept string without markers
Base85.decode("ASu!rA7]9", alphabet: :ascii85)  #=> "encoded"

# Use Z85 alphabet
Base85.decode("wO#0@wmYo", alphabet: :z85)  #=> "encoded"

# Use RFC1924 alphabet
Base85.decode("Wo~0{WMyO", alphabet: :rfc1924)  #=> "encoded"
```

## Contributing

Bug reports and pull requests are welcome on Codeberg at <https://codeberg.org/sd77/base85>.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
