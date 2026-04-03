# frozen_string_literal: true

require "toon_rails/version"
require "toon_rails/config"
require "toon_rails/middleware"

# ToonRails provides a Rack middleware to support TOON format.
module ToonRails
  # Configure ToonRails.
  #
  # Example:
  #   ToonRails.configure do |config|
  #     config.response_format = :auto
  #   end
  def self.configure
    yield(Config)
  end
end
