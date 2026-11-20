# frozen_string_literal: true

require "json"

module ::DiscourseCustomDictionary
  # Normalizes the value of a dictionary entry to the type selected by the
  # admin. The normalized value is stored in a jsonb column, so the API can
  # return real JSON types instead of strings.
  module Value
    TYPES = %w[string number boolean array json].freeze
    MAX_ARRAY_ITEMS = 1000
    MAX_JSON_BYTES = 64 * 1024

    class Error < StandardError
      attr_reader :reason

      def initialize(reason, message = nil)
        @reason = reason
        super(message || reason.to_s)
      end
    end

    module_function

    def normalize(type, raw)
      type = type.to_s
      raise Error.new(:type_invalid, "Unsupported value type: #{type}") unless TYPES.include?(type)

      case type
      when "string"
        raw.nil? ? "" : raw.to_s
      when "number"
        number(raw)
      when "boolean"
        boolean(raw)
      when "array"
        array(raw)
      when "json"
        json(raw)
      end
    end

    # Text shown in the admin editor. Arrays and objects are pretty-printed as
    # JSON, so the admin can edit them in a textarea and send the same text back.
    def to_text(type, value)
      case type.to_s
      when "array", "json"
        JSON.pretty_generate(value)
      when "boolean"
        value ? "true" : "false"
      else
        value.nil? ? "" : value.to_s
      end
    rescue JSON::GeneratorError, TypeError
      value.to_s
    end

    def number(raw)
      value =
        if raw.is_a?(Numeric)
          raw
        else
          text = raw.to_s.strip
          raise Error.new(:number_invalid) if text.empty?

          if text.match?(/\A-?\d+\z/)
            Integer(text, 10)
          else
            Float(text)
          end
        end

      raise Error.new(:number_invalid) if value.is_a?(Float) && !value.finite?

      value
    rescue ArgumentError, TypeError
      raise Error.new(:number_invalid)
    end

    def boolean(raw)
      case raw
      when true, 1, "1", "true", "TRUE", "on", "yes"
        true
      when false, 0, "0", "false", "FALSE", "off", "no"
        false
      else
        raise Error.new(:boolean_invalid)
      end
    end

    def array(raw)
      items =
        if raw.is_a?(Array)
          raw
        else
          parse_array_text(raw.to_s)
        end

      raise Error.new(:array_too_long) if items.length > MAX_ARRAY_ITEMS

      items.map { |item| scalar(item) }
    end

    def scalar(item)
      return item if item.is_a?(String) || item.is_a?(Numeric) || item == true || item == false

      raise Error.new(:array_invalid)
    end

    # Accept both a JSON array (the format the admin editor shows) and a simple
    # comma / newline separated list, so small lists do not need JSON syntax.
    def parse_array_text(text)
      text = text.to_s.strip
      return [] if text.empty?

      if text.start_with?("[")
        parsed = JSON.parse(text)
        raise Error.new(:array_invalid) unless parsed.is_a?(Array)

        parsed
      else
        text.split(/\r?\n|,/).map(&:strip).reject(&:empty?)
      end
    rescue JSON::ParserError
      raise Error.new(:array_invalid)
    end

    def json(raw)
      value = raw.is_a?(String) ? JSON.parse(raw) : raw
      raise Error.new(:json_invalid) if value.nil?

      serialized = JSON.generate(value)
      raise Error.new(:json_too_large) if serialized.bytesize > MAX_JSON_BYTES

      value
    rescue JSON::ParserError, JSON::GeneratorError, TypeError
      raise Error.new(:json_invalid)
    end
  end
end
