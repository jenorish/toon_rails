# frozen_string_literal: true

require "rspec"
require "rack/test"
require "json"

require_relative "../lib/toon_rails"

RSpec.configure do |config|
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
