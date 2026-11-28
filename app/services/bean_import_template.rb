require "base64"

class BeanImportTemplate
  class Invalid < StandardError; end

  MAX_TOKEN_BYTES = 2_400
  PATH = "bean-import".freeze

  TEXT_FIELDS = %w[
    name roaster_name country region farm farmer elevation variety harvested process
    tasting_notes purchase_url blend_percentage
  ].freeze
  FIELDS = (TEXT_FIELDS + %w[bag_size_grams roast_type blend_type decaffeinated]).freeze

  def self.encode(raw)
    token = Base64.urlsafe_encode64(JSON.generate(v: 1, bean: attributes(raw)), padding: false)
    raise Invalid if token.bytesize > MAX_TOKEN_BYTES

    token
  end

  def self.decode(token)
    raise Invalid unless token.is_a?(String) && token.bytesize <= MAX_TOKEN_BYTES &&
      token.match?(/\A[A-Za-z0-9_-]+\z/)

    payload = JSON.parse(Base64.urlsafe_decode64(token), max_nesting: 4)
    raise Invalid unless payload.is_a?(Hash) && payload["v"] == 1

    attributes(payload["bean"])
  rescue JSON::ParserError, ArgumentError
    raise Invalid
  end

  def self.attributes(raw)
    raise Invalid unless raw.is_a?(Hash)

    bean = raw.slice(*FIELDS).to_h.filter_map do |field, value|
      next if value.blank? && value != false

      [ field, normalize(field, value) ]
    end.to_h
    raise Invalid if bean["name"].blank?

    bean
  end

  def self.purchase_url(value)
    return unless value.is_a?(String)

    uri = URI.parse(value.strip)
    uri.to_s if uri.is_a?(URI::HTTP) && uri.host.present? && uri.userinfo.nil?
  rescue URI::InvalidURIError
    nil
  end

  def self.normalize(field, value)
    case field
    when "bag_size_grams"
      weight = LocalizedNumberParser.normalize_decimal(value)
      raise Invalid unless weight.to_s.match?(/\A\d{1,8}(?:\.\d{1,2})?\z/) && weight.to_d.positive?

      weight.to_s
    when "decaffeinated"
      raise Invalid unless [ true, false, "1", "0" ].include?(value)

      value == true || value == "1"
    when "roast_type"
      Bean::ROAST_TYPES.find { |type| type == value } || raise(Invalid)
    when "blend_type"
      Bean::BLEND_TYPES.find { |type| type == value } || raise(Invalid)
    else
      limit = field == "tasting_notes" || field == "purchase_url" ? 500 : 160
      raise Invalid unless value.is_a?(String) && value.valid_encoding? && value.length <= limit && !value.include?("\0")
      raise Invalid if field == "purchase_url" && !purchase_url(value)

      value.strip
    end
  end
  private_class_method :normalize
end
