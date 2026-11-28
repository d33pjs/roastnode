require "net/http"

class BeanconquerorBeanLink
  class Unavailable < StandardError; end

  HOSTS = %w[beanconqueror.com www.beanconqueror.com].freeze
  ENDPOINT = URI("https://backend.beanconqueror.com/Roaster/GetBeanFromQrCodeId").freeze
  MAX_BODY_BYTES = 128.kilobytes

  def self.code(uri, query)
    return unless uri.is_a?(URI::HTTPS) && HOSTS.include?(uri.host.downcase) && uri.port == 443
    return unless uri.path.in?([ "", "/", "/bean.html" ]) && query.one?

    key = uri.path == "/bean.html" ? "id" : "qr"
    value = query[key]
    value.downcase if value&.match?(/\A[0-9a-f]{8}\z/i)
  end

  def self.attributes(code)
    raw = fetch(code)
    raise Unavailable unless raw.is_a?(Hash) && raw["error"].nil? && raw["name"].is_a?(String) && raw["name"].present?

    detail = raw["bean_information"].is_a?(Array) ? raw["bean_information"].first : nil
    detail = {} unless detail.is_a?(Hash)

    result = {
      "name" => raw["name"],
      "roaster_name" => raw["roaster"],
      "bag_size_grams" => positive_weight(raw["weight"]),
      "decaffeinated" => raw["decaffeinated"] == true,
      "roast_type" => { 0 => "filter", 1 => "espresso", 2 => "omni" }[raw["bean_roasting_type"]],
      "blend_type" => { 1 => "single_origin", 2 => "blend" }[raw["beanMix"]],
      "purchase_url" => purchase_url(raw["url"]),
      "tasting_notes" => raw["aromatics"],
      "harvested" => detail["harvest_time"],
      "blend_percentage" => detail["percentage"]&.to_s,
      "process" => detail["processing"]
    }.merge(detail.slice("country", "region", "farm", "farmer", "elevation", "variety"))
    result["tasting_notes"] = result["tasting_notes"].first(500) if result["tasting_notes"].is_a?(String)
    result = result.transform_values { |value| value.is_a?(String) ? value.delete("\0").strip : value }
    attributes = BeanImportTemplate.attributes(result)
    attributes.merge("roast_date" => roast_date(raw["roastingDate"]))
  rescue BeanImportTemplate::Invalid
    raise Unavailable
  end

  def self.fetch(code)
    uri = ENDPOINT.dup
    uri.query = URI.encode_www_form(id: code)
    http = Net::HTTP.new(uri.host, uri.port, nil)
    http.use_ssl = true
    http.open_timeout = 3
    http.read_timeout = 4
    http.max_retries = 0

    body = +""
    Timeout.timeout(8) do
      http.request(Net::HTTP::Get.new(uri, "Accept" => "application/json")) do |response|
        raise Unavailable unless response.is_a?(Net::HTTPSuccess)

        response.read_body do |chunk|
          raise Unavailable if body.bytesize + chunk.bytesize > MAX_BODY_BYTES

          body << chunk
        end
      end
    end
    JSON.parse(body, max_nesting: 12)
  rescue Timeout::Error, SocketError, SystemCallError, IOError, OpenSSL::SSL::SSLError,
      Net::HTTPBadResponse, Net::HTTPHeaderSyntaxError, JSON::ParserError
    raise Unavailable
  end

  def self.positive_weight(value)
    return unless value.is_a?(Numeric) && value.positive? && value < 100_000_000

    value.to_d.round(2).to_s("F")
  end

  def self.roast_date(value)
    Date.iso8601(value) if value.is_a?(String)
  rescue Date::Error
    nil
  end

  def self.purchase_url(value)
    return unless value.is_a?(String)

    value = value.strip
    value = "https://#{value}" if value.match?(/\Awww\./i)
    BeanImportTemplate.purchase_url(value)
  end
  private_class_method :positive_weight, :roast_date, :purchase_url
end
