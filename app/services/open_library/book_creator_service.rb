module OpenLibrary
  class BookCreatorService
    def initialize(search_service: BookSearchService.new)
      @search_service = search_service
    end

    def create_from_isbn(isbn)
      book_data = @search_service.search_by_isbn(isbn)
      
      book = Book.find_or_initialize_by(isbn: book_data[:isbn])
      book.assign_attributes(book_data)
      
      if book.save
        { success: true, book: book }
      else
        { success: false, errors: book.errors.full_messages }
      end
    rescue BookSearchService::BookNotFoundError => e
      { success: false, error: :not_found, message: e.message }
    rescue BookSearchService::InvalidIsbnError => e
      { success: false, error: :invalid_isbn, message: e.message }
    rescue BookSearchService::ApiConnectionError => e
      { success: false, error: :api_error, message: e.message }
    end
  end
end

