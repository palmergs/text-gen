# frozen_string_literal: true

require_relative "lib/text/gen/version"

Gem::Specification.new do |spec|
  spec.name = "text-gen"
  spec.version = Text::Gen::VERSION
  spec.authors = ["G Palmer"]
  spec.email = ["palmergs@gmail.com"]

  spec.summary = "Build random text strings from rules"
  spec.description = <<~STR
    Library to build random text strings from rules defined as ruby hashes.
    Rules consist of Builders, which have Items which are componsed of Segments.
    Generated text can be modified with filters.
  STR
  spec.homepage = "https://github.com/palmergs/text-gen"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["rubygems_mfa_required"] = "true"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/palmergs/text-gen"
  spec.metadata["changelog_uri"] = "https://github.com/palmergs/text-gen/blob/release/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore .rspec spec/ .github/ .rubocop.yml])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Uncomment to register a new dependency of your gem
  spec.add_dependency "dice_nom_shim", "~> 0.5.0"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
