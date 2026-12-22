# frozen_string_literal: true

require_relative "lib/cleo_instruments/version"

Gem::Specification.new do |spec|
  spec.name = "cleo_instruments"
  spec.version = CleoInstruments::VERSION
  spec.authors = [
    "Gavin Morrice",
    "Tom Winter",
    "Murad Iusufov",
    "Stephen Bartholomew",
    "Rob Stevenson",
    "Josh Fleck",
    "Cassiopeia Johnstone",
    "Magda Cembor",
  ]

  spec.summary = "Instrumentation framework for Rails applications"
  spec.description = [
    "ActiveSupport::Notifications-based instrumentation that makes instruments",
    "first-class citizens in Rails applications for counting, gauging, timing,",
    "logging and exception handling",
  ].join(" ")
  spec.homepage = "https://github.com/meetcleo/cleo_instruments"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.4.0"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile test/ .circleci/ .rubocop.yml .gitignore])
    end
  end
  spec.require_paths = ["lib"]

  spec.add_dependency "activesupport", ">= 8.0", "< 9"
end
