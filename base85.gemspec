# frozen_string_literal: true

require_relative "lib/base85/version"

Gem::Specification.new do |spec|
  spec.name = "base85"
  spec.version = Base85::VERSION
  spec.authors = ["sd77"]
  spec.email = ["sd@ld77.eu"]

  spec.summary = "Base85 encoding and decoding gem"
  spec.description = <<~ENDOFDESCRIPTION
    Encode and decode base85 data. Multiple alphabets are supported (standard,
    Ascii85, Z85 or RFC 1924).
  ENDOFDESCRIPTION
  spec.homepage = "https://codeberg.org/sd77/base85"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "https://codeberg.org/sd77/base85/src/branch/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (File.expand_path(f) == __FILE__) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git .circleci appveyor Gemfile])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Uncomment to register a new dependency of your gem
  # spec.add_dependency "example-gem", "~> 1.0"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
  spec.metadata["rubygems_mfa_required"] = "true"
end
