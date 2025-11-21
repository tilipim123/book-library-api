module OpenLibrary
  class BookSearchService
    class BookNotFoundError < StandardError; end
    class InvalidIsbnError < StandardError; end
    class ApiConnectionError < StandardError; end

    def initialize(client: Client.new)
      @client = client
    end

    def search_by_isbn(isbn)
      normalized_isbn = normalize_isbn(isbn)
      validate_isbn!(normalized_isbn)

      data = @client.fetch_book_by_isbn(normalized_isbn)
      
      raise BookNotFoundError, "Book with ISBN '#{isbn}' not found" if data.nil?

      parse_book_data(data, normalized_isbn)
    end

    private

    def normalize_isbn(isbn)
      return '' if isbn.nil?
      isbn.to_s.gsub(/[^0-9X]/i, '')
    end

    def validate_isbn!(isbn)
      raise InvalidIsbnError, "ISBN cannot be empty" if isbn.empty?
      unless isbn.match?(/^[0-9]+[0-9X]?$/i) && (isbn.length == 10 || isbn.length == 13)
        raise InvalidIsbnError, "Invalid ISBN format"
      end
    end

    def parse_book_data(data, isbn)
      {
        isbn: isbn,
        title: extract_title(data),
        publication_year: extract_publication_year(data),
        number_of_pages: extract_number_of_pages(data),
        raw_data: data
      }
    end

    def extract_title(data)
      data[:title] || data[:full_title] || data['title'] || data['full_title'] || 'Unknown Title'
    end

    def extract_publication_year(data)
      publish_date = data[:publish_date] || data['publish_date']
      return nil unless publish_date
      
      match = publish_date.to_s.match(/\d{4}/)
      match ? match[0].to_i : nil
    end

    def extract_number_of_pages(data)
      pages = data[:number_of_pages] || data['number_of_pages']
      pages&.to_i
    end
  end
end
