# frozen_string_literal: true

module ToonRails
  # Raised when TOON cannot be parsed.
  class ParseError < StandardError; end

  # Parser converts TOON text into a JSON-like Ruby Hash.
  #
  # Supported (opinionated) TOON format:
  #
  #   reviews [2] {
  #     id, customer, rating, comment, verified
  #   }:
  #   201, Developer Creation, 5, Hello World, true
  #   202, Ram, 4, developer, false
  #
  # Notes:
  # - Collection name is taken from the first token.
  # - Optional [n] is ignored (can be used for human readability).
  # - Fields can appear on the same line as '{' or on the next line.
  # - Values are CSV-like; commas separate fields.
  class Parser
    HEADER_RE = /\A(?<name>[A-Za-z_][\w\-]*)\s*(\[(?<count>\d+)\])?\s*\{\s*(?<fields_inline>[^}]*)\}\s*:\s*\z/

    def self.parse(text, coerce_types: Config.coerce_types, default_collection: Config.default_collection)
      raise ParseError, "Empty TOON payload" if text.nil? || text.strip.empty?

      lines = text.lines.map { |l| l.strip }.reject(&:empty?)
      raise ParseError, "Invalid TOON payload" if lines.empty?

      name = nil
      fields = nil
      data_start_index = nil

      # Case 1: Single-line header
      if (m = HEADER_RE.match(lines[0]))
        name = m[:name]
        fields = split_fields(m[:fields_inline])
        data_start_index = 1
      else
        # Case 2: Multi-line header
        header_line = lines[0]
        name = header_line.split.first || default_collection

        open_brace_index = lines.find_index { |l| l.include?("{") }
        close_brace_index = lines.find_index { |l| l.include?("}:") || l == "}:" }
        raise ParseError, "TOON header must contain '{' and '}:'" unless open_brace_index && close_brace_index

        header_section = lines[open_brace_index..close_brace_index].join(" ")
        fields_text = header_section[/\{(.*)\}:/, 1]
        raise ParseError, "Missing fields list" if fields_text.nil?

        fields = split_fields(fields_text)
        data_start_index = close_brace_index + 1
      end

      raise ParseError, "Missing collection name" if name.nil? || name.strip.empty?
      raise ParseError, "Missing fields" if fields.nil? || fields.empty?

      data_lines = lines[data_start_index..] || []
      records = data_lines.map do |row|
        values = split_values(row)
        # Allow fewer values (missing trailing columns) by padding nils
        values += [nil] * (fields.length - values.length) if values.length < fields.length

        record = {}
        fields.each_with_index do |f, idx|
          record[f] = coerce_types ? coerce(values[idx]) : values[idx]
        end
        record
      end

      { name => records }
    end

    def self.split_fields(fields_text)
      fields_text.split(",").map { |f| f.strip }.reject(&:empty?)
    end

    # Lightweight CSV splitting. Replace with Ruby's CSV for full quoting/escaping support.
    def self.split_values(row)
      row.split(",").map { |v| v.strip }
    end

    def self.coerce(value)
      return nil if value.nil?

      v = value.strip
      return nil if v.empty? || v.casecmp("null").zero?
      return true if v.casecmp("true").zero?
      return false if v.casecmp("false").zero?
      return v.to_i if v.match?(/\A-?\d+\z/)
      return v.to_f if v.match?(/\A-?\d+\.\d+\z/)

      v
    end
  end
end
