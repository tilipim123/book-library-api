module Api
  module V1
    class BooksController < Api::V1::BaseController
      before_action :set_book, only: [:show, :destroy]

      # GET /api/v1/books
      def index
        @books = Book.order(created_at: :desc)
        render json: @books.map { |book| book_response(book) }, status: :ok
      end

      # GET /api/v1/books/:id
      def show
        render json: book_response(@book), status: :ok
      end

      # POST /api/v1/books/search
      def search
        isbn = params[:isbn]
        
        if isbn.blank?
          return render json: { error: 'ISBN is required' }, status: :unprocessable_entity
        end

        search_service = OpenLibrary::BookSearchService.new
        book_data = search_service.search_by_isbn(isbn)
        
        render json: { 
          success: true,
          data: book_data
        }, status: :ok

      rescue OpenLibrary::BookSearchService::BookNotFoundError => e
        render json: { 
          error: 'Book not found',
          message: e.message 
        }, status: :not_found

      rescue OpenLibrary::BookSearchService::InvalidIsbnError => e
        render json: { 
          error: 'Invalid ISBN',
          message: e.message 
        }, status: :unprocessable_entity

      rescue OpenLibrary::BookSearchService::ApiConnectionError => e
        render json: { 
          error: 'API connection error',
          message: e.message 
        }, status: :service_unavailable
      end

      # POST /api/v1/books
      def create
        isbn = params[:isbn]
        
        if isbn.blank?
          return render json: { error: 'ISBN is required' }, status: :unprocessable_entity
        end

        creator_service = OpenLibrary::BookCreatorService.new
        result = creator_service.create_from_isbn(isbn)

        if result[:success]
          render json: { 
            success: true,
            message: 'Book saved successfully',
            data: book_response(result[:book])
          }, status: :created
        else
          case result[:error]
          when :not_found
            render json: { error: 'Book not found', message: result[:message] }, status: :not_found
          when :invalid_isbn
            render json: { error: 'Invalid ISBN', message: result[:message] }, status: :unprocessable_entity
          when :api_error
            render json: { error: 'API error', message: result[:message] }, status: :service_unavailable
          else
            render json: { error: 'Validation failed', errors: result[:errors] }, status: :unprocessable_entity
          end
        end
      end

      # DELETE /api/v1/books/:id
      def destroy
        @book.destroy
        render json: { 
          success: true,
          message: 'Book deleted successfully' 
        }, status: :ok
      end

      private

      def set_book
        @book = Book.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Book not found' }, status: :not_found
      end

      def book_response(book)
        {
          id: book.id,
          isbn: book.isbn,
          title: book.title,
          publication_year: book.publication_year,
          number_of_pages: book.number_of_pages,
          raw_data: book.raw_data,
          created_at: book.created_at,
          updated_at: book.updated_at
        }
      end
    end
  end
end

