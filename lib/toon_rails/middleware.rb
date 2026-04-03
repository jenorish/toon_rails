# frozen_string_literal: true

require "rack/request"
require "json"
require "stringio"

require "toon_rails/parser"
require "toon_rails/serializer"
require "toon_rails/config"

module ToonRails
  # Rack middleware that:
  # 1) Parses TOON request bodies and converts them into JSON for Rails.
  # 2) Optionally converts JSON responses into TOON.
  #
  # This allows your Rails app to remain JSON-native while supporting TOON at the edges.
  class Middleware
    def initialize(app)
      @app = app
    end

    def call(env)
      request = Rack::Request.new(env)

      begin
        handle_request!(request, env)
      rescue ParseError => e
        return [
          400,
          { "Content-Type" => "application/json" },
          [{ error: "invalid_toon", message: e.message }.to_json]
        ]
      end

      status, headers, body = @app.call(env)

      begin
        status, headers, body = handle_response!(request, status, headers, body)
      rescue JSON::ParserError
        # If response isn't JSON, skip conversion.
      end

      [status, headers, body]
    end

    private

    def handle_request!(request, env)
      return unless Config.enable_request_parsing
      return unless request.content_type == Config.toon_mime_type

      raw = request.body.read
      parsed = Parser.parse(raw)

      # Replace rack input with JSON so Rails can parse params normally.
      json = parsed.to_json
      env["toon_rails.original_content_type"] = env["CONTENT_TYPE"]
      env["rack.input"] = StringIO.new(json)
      env["CONTENT_LENGTH"] = json.bytesize.to_s
      env["CONTENT_TYPE"] = "application/json"
    ensure
      request.body.rewind if request.body.respond_to?(:rewind)
    end

    def handle_response!(request, status, headers, body)
      return [status, headers, body] unless Config.enable_response_rendering

      desired = Config.response_format
      accept = request.get_header("HTTP_ACCEPT").to_s
      wants_toon = accept.include?(Config.toon_mime_type)

      should_convert = case desired
                       when :toon then true
                       when :json then false
                       else
                         wants_toon
                       end

      return [status, headers, body] unless should_convert

      # Read entire response body.
      payload = +""
      body.each { |chunk| payload << chunk.to_s }

      parsed = JSON.parse(payload)
      toon = Serializer.serialize(parsed)

      new_headers = headers.dup
      new_headers["Content-Type"] = Config.toon_mime_type
      new_headers["Content-Length"] = toon.bytesize.to_s

      [status, new_headers, [toon]]
    end
  end
end
