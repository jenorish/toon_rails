# ToonRails

Convert between **TOON** and **JSON** formats seamlessly in your Rails (or Rack) application.

ToonRails is a lightweight Rack middleware that enables any Rack-based application to send and receive data in TOON format while maintaining JSON-native operations internally. Perfect for APIs that need to support alternative, human-readable data formats.

---

## What is TOON?

TOON (Tabular Object-Oriented Notation) is a human-readable, whitespace-aware format for representing structured data. It's designed to be more readable than CSV while remaining compact and type-aware.

### Example TOON Format

```
reviews [2] {
  id, customer, rating, comment, verified
}:
201, Developer Creation, 5, Hello World, true
202, Ram, 4, developer, false
```

This represents:

```json
{
  "reviews": [
    {"id": 201, "customer": "Developer Creation", "rating": 5, "comment": "Hello World", "verified": true},
    {"id": 202, "customer": "Ram", "rating": 4, "comment": "developer", "verified": false}
  ]
}
```

---

## Features

- 🔄 **Bidirectional Conversion**: Parse incoming TOON requests → JSON, render JSON responses → TOON
- 🎯 **Content Negotiation**: Smart `Accept` header detection (`:auto` mode) to serve the right format
- 🧠 **Type Coercion**: Automatically detect and convert values to appropriate types (integers, booleans, etc.)
- 🔌 **Drop-in Middleware**: No changes to your existing Rails/Rack application logic required
- ⚙️ **Highly Configurable**: Control parsing, rendering, MIME types, and conversion modes
- 🚀 **Lightweight**: Minimal dependencies, fast parsing

---

## Installation

Add to your Gemfile:

```ruby
gem "toon_rails"
```

Then run:

```bash
bundle install
```

---

## Quick Start

### 1. Add Middleware

In `config/application.rb`:

```ruby
config.middleware.use ToonRails::Middleware
```

### 2. Configure (Optional)

Create `config/initializers/toon_rails.rb`:

```ruby
ToonRails.configure do |config|
  # Enable/disable TOON parsing for incoming requests
  config.enable_request_parsing = true

  # Enable/disable TOON rendering for outgoing responses
  config.enable_response_rendering = true

  # Response format mode:
  #   :auto  → render TOON only when client sends Accept: application/toon+plain (default)
  #   :json  → never convert responses, always serve JSON
  #   :toon  → always convert JSON responses to TOON (when possible)
  config.response_format = :auto

  # Custom MIME type (default: "application/toon+plain")
  config.toon_mime_type = "application/toon+plain"

  # Enable automatic type coercion (default: true)
  config.coerce_types = true
end
```

---

## Usage Guide

### Receiving TOON Requests

Send a request with `Content-Type: application/toon+plain`:

```bash
curl -X POST https://your-api.com/reviews \
  -H "Content-Type: application/toon+plain" \
  -d 'reviews [2] {\n        id, customer, rating\n      }:\n      201, John, 5\n      202, Jane, 4'
```

The middleware automatically:
1. Parses the TOON payload
2. Converts it to JSON
3. Makes params available to your Rails controller as usual

Your controller receives normalized JSON:

```ruby
def create
  @review = Review.create(params.require(:reviews).first)
end
```

### Sending TOON Responses

Set the response format behavior:

#### Option 1: Content Negotiation (`:auto` mode - default)

Client requests with `Accept: application/toon+plain`:

```bash
curl -H "Accept: application/toon+plain" https://your-api.com/reviews
```

Response is automatically converted to TOON if `enable_response_rendering` is true.

#### Option 2: Always TOON (`:toon` mode)

Set `config.response_format = :toon` to always convert JSON to TOON format.

#### Option 3: Always JSON (`:json` mode)

Set `config.response_format = :json` to never convert responses, regardless of client preferences.

---

## Configuration Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `enable_request_parsing` | Boolean | `true` | Parse incoming TOON requests |
| `enable_response_rendering` | Boolean | `true` | Convert JSON responses to TOON |
| `response_format` | Symbol | `:auto` | Response conversion mode (`:auto`, `:json`, `:toon`) |
| `toon_mime_type` | String | `"application/toon+plain"` | MIME type for TOON content |
| `coerce_types` | Boolean | `true` | Automatically detect and convert data types |

---

## Error Handling

### Invalid TOON Requests

If TOON parsing fails, the middleware returns a 400 Bad Request:

```json
{
  "error": "invalid_toon",
  "message": "Unexpected format at line 2: missing closing bracket"
}
```

Handle this in your application as needed.

---

## TOON Format Notes

- **Comma-separated values**: This gem uses a lightweight CSV-like parser
- **Full CSV compatibility**: To support complete CSV quoting/escaping rules, you can swap the parser to use Ruby's `CSV` module
- **Type detection**: When `coerce_types` is enabled, values are automatically converted to integers, booleans, and other native types
- **Structure**: TOON supports arrays of objects with named columns

---

## Testing

Run the test suite:

```bash
bundle exec rspec
```

---

## Examples

### POST with TOON Request & TOON Response

```bash
# Request
curl -X POST https://api.example.com/products \
  -H "Content-Type: application/toon+plain" \
  -H "Accept: application/toon+plain" \
  -d 'products [1] { id, name, price }:\n      1, Laptop, 999.99'

# Response (TOON format)
products [1] { id, name, price, created_at }:\n1, Laptop, 999.99, 2026-04-03T10:00:00Z
```

### GET with Content Negotiation

```bash
# Request with Accept header
curl https://api.example.com/products \
  -H "Accept: application/toon+plain"

# Response is TOON format (if enable_response_rendering is true)
```

---

## License

MIT

---

## Contributing

Bug reports, feature requests, and pull requests are welcome on GitHub at https://github.com/jenorish/toon_rails
