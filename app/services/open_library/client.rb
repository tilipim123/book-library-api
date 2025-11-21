module OpenLibrary
  class Client
    class ApiConnectionError < StandardError; end
    
    BASE_URL = 'https://openlibrary.org'.freeze
    TIMEOUT = 10
    MAX_REDIRECTS = 5

    def initialize
      @connection = Faraday.new(url: BASE_URL) do |faraday|
        faraday.request :retry, max: 3, interval: 0.5, backoff_factor: 2
        faraday.adapter Faraday.default_adapter
        faraday.options.timeout = TIMEOUT
        faraday.options.open_timeout = TIMEOUT
      end
    end

    def fetch_book_by_isbn(isbn)
      response = get_with_redirects("/isbn/#{isbn}.json")
      
      case response.status
      when 200
        parse_response(response)
      when 404
        nil
      else
        raise ApiConnectionError.new("API returned status #{response.status}")
      end
    rescue Faraday::TimeoutError
      raise ApiConnectionError.new("Request timeout")
    rescue Faraday::ConnectionFailed => e
      raise ApiConnectionError.new("Connection failed: #{e.message}")
    rescue Faraday::Error => e
      raise ApiConnectionError.new("API error: #{e.message}")
    end

    private

    def parse_response(response)
      body = response.body
      return body if body.is_a?(Hash)
      
      if body.is_a?(String)
        JSON.parse(body, symbolize_names: true)
      else
        body
      end
    rescue JSON::ParserError => e
      Rails.logger.error("Failed to parse JSON: #{e.message}")
      Rails.logger.error("Response body: #{body}")
      raise ApiConnectionError.new("Invalid JSON response from API")
    end

    def get_with_redirects(path, redirect_count = 0)
      raise ApiConnectionError.new("Too many redirects") if redirect_count >= MAX_REDIRECTS
      
      response = @connection.get(path)
      
      if [301, 302, 303, 307, 308].include?(response.status)
        location = response.headers['location']
        if location
          if location.start_with?('http')
            response = Faraday.get(location) do |req|
              req.options.timeout = TIMEOUT
              req.options.open_timeout = TIMEOUT
            end
          else
            return get_with_redirects(location, redirect_count + 1)
          end
        end
      end
      
      response
    end
  end
end
