# Base85

Base85 is a pure Ruby gem to encode/decode data using Base85 encoding.

## Installation

Install the gem and add to the application's Gemfile by executing:

    bundle add base85

If bundler is not being used to manage dependencies, install the gem by executing:

    gem install base85

## Usage

To encode a string:

```ruby
require "base85"

Base85.encode("test1")  #=> "FCfN80`"
```

To decode a string:

```ruby
require "base85"

Base85.decode("!!!!!")  #=> "\u0000\u0000\u0000\u0000"
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `bundle exec rake spec` to run the tests. You can also run `bundle exec bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on Codeberg at <https://codeberg.org/sd77/base85>.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
