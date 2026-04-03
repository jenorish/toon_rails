# frozen_string_literal: true

require_relative "lib/toon_rails/version"

Gem::Specification.new do |spec|
  spec.name          = "toon_rails"
  spec.version       = ToonRails::VERSION
  spec.authors       = ["YOUR_NAME"]
  spec.email         = ["your.email@example.com"]

  spec.summary       = "Rails middleware that adds TOON request/response support by converting TOON ↔ JSON."
  spec.description   = "ToonRails provides a Rack middleware for Ruby on Rails (and Rack apps) to parse TOON payloads into JSON and optionally serialize JSON responses back to TOON based on configuration or Accept headers."
  spec.homepage      = "https://github.com/your-org/toon_rails"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 2.7.0"

  # Files included in the gem. When built from a git repo, prefer git ls-files.
  # This fallback keeps it buildable even without git.
  spec.files = if system("git rev-parse --is-inside-work-tree > /dev/null 2>&1")
                 `git ls-files -z`.split("\x0")
               else
                 Dir.glob("{lib,spec}/**/*") + %w[README.md LICENSE.txt Rakefile Gemfile]
               end

  spec.require_paths = ["lib"]

  spec.add_dependency "rack", ">= 2.2"

  spec.add_development_dependency "rake", ">= 13.0"
  spec.add_development_dependency "rspec", ">= 3.12"
  spec.add_development_dependency "rack-test", ">= 2.1"
end
