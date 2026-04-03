# frozen_string_literal: true

require "rack/mock"

RSpec.describe ToonRails::Middleware do
  it "converts TOON request bodies to JSON" do
    toon = <<~TOON
      reviews {
        id, rating
      }:
      1, 5
    TOON

    env = Rack::MockRequest.env_for(
      "/",
      method: "POST",
      input: toon,
      "CONTENT_TYPE" => ToonRails::Config.toon_mime_type
    )

    app = ->(e) do
      body = e["rack.input"].read
      e["rack.input"].rewind
      [200, { "Content-Type" => "application/json" }, [body]]
    end

    mid = described_class.new(app)
    status, headers, body = mid.call(env)

    expect(status).to eq(200)
    expect(headers["Content-Type"]).to include("application/json")
    parsed = JSON.parse(body.each.to_a.join)
    expect(parsed["reviews"].first["rating"]).to eq(5)
  end

  it "returns 400 on invalid TOON" do
    env = Rack::MockRequest.env_for(
      "/",
      method: "POST",
      input: "invalid",
      "CONTENT_TYPE" => ToonRails::Config.toon_mime_type
    )

    mid = described_class.new(->(_env) { [200, { "Content-Type" => "application/json" }, ["{}"]] })
    status, headers, body = mid.call(env)

    expect(status).to eq(400)
    expect(headers["Content-Type"]).to include("application/json")
    parsed = JSON.parse(body.each.to_a.join)
    expect(parsed["error"]).to eq("invalid_toon")
  end

  it "converts JSON responses to TOON when Accept asks for it (auto)" do
    ToonRails::Config.response_format = :auto

    json = { "reviews" => [{ "id" => 1, "rating" => 5 }] }.to_json
    env = Rack::MockRequest.env_for(
      "/",
      method: "GET",
      "HTTP_ACCEPT" => ToonRails::Config.toon_mime_type
    )

    app = ->(_env) { [200, { "Content-Type" => "application/json" }, [json]] }
    mid = described_class.new(app)

    status, headers, body = mid.call(env)

    expect(status).to eq(200)
    expect(headers["Content-Type"]).to eq(ToonRails::Config.toon_mime_type)
    expect(body.each.to_a.join).to include("reviews")
  end
end
