# ToonRails

**ToonRails** is a lightweight Rack middleware that adds **TOON** format support to Ruby on Rails (and any Rack app).
It converts:

- **Incoming** `application/toon+plain` requests → **JSON** (so Rails can parse params normally)
- **Outgoing** JSON responses → **TOON** (optional, configurable)

Your application remains JSON-native internally.

---

## TOON Content-Type

Default MIME type:

- `application/toon+plain`

You can customize it via `ToonRails.configure`.

---

## Supported TOON Shape (Opinionated)

```text
reviews [2] {
  id, customer, rating, comment, verified
}:
201, Developer Creation, 5, Hello World, true
202, Ram, 4, developer, false
```

Converted JSON (Ruby Hash) shape:

```json
{
  "reviews": [
    {"id": 201, "customer": "Developer Creation", "rating": 5, "comment": "Hello World", "verified": true},
    {"id": 202, "customer": "Ram", "rating": 4, "comment": "developer", "verified": false}
  ]
}
```

> Note: This gem uses a lightweight comma-separated value splitter.
> If you need full CSV quoting/escaping rules, swap parsing to Ruby's `CSV`.

---

## Installation

Add to your Gemfile:

```ruby
gem "toon_rails"
```

Then:

```bash
bundle install
```

---

## Rails Setup

Add middleware (e.g., `config/application.rb`):

```ruby
config.middleware.use ToonRails::Middleware
```

Create initializer `config/initializers/toon_rails.rb`:

```ruby
ToonRails.configure do |config|
  config.enable_request_parsing = true
  config.enable_response_rendering = true

  # :auto -> render TOON only when client sends Accept: application/toon+plain
  # :json -> never convert responses
  # :toon -> always convert JSON responses to TOON (when possible)
  config.response_format = :auto

  config.toon_mime_type = "application/toon+plain"
  config.coerce_types = true
end
```

---

## Request Handling

### Input

- `Content-Type: application/toon+plain`
- Body: TOON payload

### Behavior

- Middleware parses TOON → JSON
- Rails receives a normal JSON body and can read params as usual

### Error behavior

If parsing fails:

- `400 Bad Request`
- JSON body: `{ "error": "invalid_toon", "message": "..." }`

---

## Response Handling

Response conversion is controlled by `response_format`:

- `:auto` (default): Converts JSON responses to TOON **only if** request includes `Accept: application/toon+plain`.
- `:json`: Never converts responses.
- `:toon`: Always tries to convert JSON responses to TOON.

---

## Running Tests

```bash
bundle exec rspec
```

---

## License

MIT
