# frozen_string_literal: true

module ToonRails
  # Global configuration for ToonRails.
  # Configure via ToonRails.configure in a Rails initializer.
  module Config
    class << self
      # Enable parsing inbound requests when Content-Type is TOON.
      attr_accessor :enable_request_parsing

      # Enable converting outbound responses to TOON.
      attr_accessor :enable_response_rendering

      # Response format strategy:
      #   :auto -> convert to TOON only when client Accept includes TOON.
      #   :json -> never convert responses.
      #   :toon -> always attempt to convert JSON responses to TOON.
      attr_accessor :response_format

      # Default collection name if TOON header is missing.
      attr_accessor :default_collection

      # Whether to coerce scalar values (true/false/null/number) to Ruby types.
      attr_accessor :coerce_types

      # Which request header to use as correlation id (optional).
      attr_accessor :correlation_header

      # Content type string for TOON.
      attr_accessor :toon_mime_type
    end

    self.enable_request_parsing = true
    self.enable_response_rendering = true
    self.response_format = :auto
    self.default_collection = "data"
    self.coerce_types = true
    self.correlation_header = "X-Correlation-ID"
    self.toon_mime_type = "application/toon+plain"
  end
end
