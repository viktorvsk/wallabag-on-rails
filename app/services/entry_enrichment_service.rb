require "net/http"
require "uri"
require "json"

class EntryEnrichmentService
  class EnrichmentError < StandardError; end

  def initialize(url)
    @url = url
    @graby_host = ENV.fetch("GRABY_WEB_HOST", "localhost:8080")
  end

  def call
    response = fetch_from_graby
    parse_response(response)
  rescue StandardError => e
    raise EnrichmentError, "Failed to enrich entry: #{e.message}"
  end

  private

  def fetch_from_graby
    if @graby_host.include?(":")
      host, port = @graby_host.split(":", 2)
      uri = URI("http://#{host}:#{port}/extract_from_url")
    else
      uri = URI("http://#{@graby_host}/extract_from_url")
    end
    uri.query = URI.encode_www_form(url: @url)

    http = Net::HTTP.new(uri.host, uri.port)
    http.read_timeout = 30
    http.open_timeout = 10

    request = Net::HTTP::Get.new(uri.request_uri)
    response = http.request(request)

    unless response.is_a?(Net::HTTPSuccess)
      raise EnrichmentError, "HTTP error: #{response.code} #{response.message}"
    end

    response.body
  rescue Timeout::Error, Net::ReadTimeout, Net::OpenTimeout => e
    raise EnrichmentError, "Timeout error: #{e.message}"
  rescue Errno::ECONNREFUSED, SocketError => e
    raise EnrichmentError, "Connection error: #{e.message}"
  end

  def parse_response(body)
    data = JSON.parse(body)
    content = data["content"]

    {
      title: data["title"],
      content: content,
      language: data["language"],
      published_at: parse_published_at(data["published_at"]),
      authors: data["authors"],
      origin_url: data["origin_url"],
      reading_time: calculate_reading_time(content)
    }
  rescue JSON::ParserError => e
    raise EnrichmentError, "Invalid JSON response: #{e.message}"
  end

  def calculate_reading_time(content)
    return 0 if content.blank?

    text = strip_html_tags(content)
    word_count = count_words(text)
    return 0 if word_count.zero?

    reading_time = (word_count / 200.0).ceil
    [ reading_time, 1 ].max
  end

  def strip_html_tags(html)
    return "" if html.blank?

    html.gsub(/<[^>]*>/, " ").gsub(/\s+/, " ").strip
  end

  def count_words(text)
    return 0 if text.blank?

    text.split(/\s+/).reject(&:empty?).count
  end

  def parse_published_at(value)
    return nil if value.blank?

    Time.parse(value)
  rescue ArgumentError
    nil
  end
end
