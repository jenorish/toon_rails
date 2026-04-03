# frozen_string_literal: true

module ToonRails
  # Serializer converts a JSON-like Hash into TOON text.
  #
  # Expected input:
  #   { "reviews" => [ {"id"=>201, "rating"=>5}, ... ] }
  #
  # Output:
  #   reviews [2] {
  #     id, rating
  #   }:
  #   201, 5
  #   ...
  class Serializer
    def self.serialize(hash)
      raise ArgumentError, "Expected Hash" unless hash.is_a?(Hash)

      root_key = hash.keys.first
      records = hash[root_key]

      # Allow a single object to be rendered as a 1-row table.
      records = [records] if records.is_a?(Hash)
      records ||= []

      return "" if root_key.nil?

      fields = records.first.is_a?(Hash) ? records.first.keys : []

      out = []
      out << "#{root_key} [#{records.length}] {"
      out << "  #{fields.join(', ')}" unless fields.empty?
      out << "}:"

      records.each do |record|
        next unless record.is_a?(Hash)

        out << fields.map { |f| scalar_to_toon(record[f]) }.join(", ")
      end

      out.join("
")
    end

    def self.scalar_to_toon(value)
      case value
      when TrueClass then "true"
      when FalseClass then "false"
      when NilClass then "null"
      else
        value.to_s
      end
    end
  end
end
