require 'swagger_helper'

RSpec.describe 'Books API', type: :request do
  path '/api/v1/books/search' do
    post 'Search for a book by ISBN' do
      tags 'Books'
      consumes 'application/json'
      produces 'application/json'
      
      parameter name: :book_params, in: :body, schema: {
        type: :object,
        properties: {
          isbn: { type: :string, example: '9780451524935' }
        },
        required: ['isbn']
      }

      response '200', 'book found' do
        schema type: :object,
          properties: {
            success: { type: :boolean },
            data: {
              type: :object,
              properties: {
                isbn: { type: :string },
                title: { type: :string },
                publication_year: { type: :integer, nullable: true },
                number_of_pages: { type: :integer, nullable: true },
                raw_data: { type: :object }
              }
            }
          }

        let(:book_params) { { isbn: '9780451524935' } }
        run_test!
      end

      response '404', 'book not found' do
        let(:book_params) { { isbn: '9999999999999' } }
        run_test!
      end

      response '422', 'invalid ISBN' do
        let(:book_params) { { isbn: '123' } }
        run_test!
      end
    end
  end

  path '/api/v1/books' do
    get 'List all saved books' do
      tags 'Books'
      produces 'application/json'

      response '200', 'books listed' do
        schema type: :array,
          items: {
            type: :object,
            properties: {
              id: { type: :integer },
              isbn: { type: :string },
              title: { type: :string },
              publication_year: { type: :integer, nullable: true },
              number_of_pages: { type: :integer, nullable: true },
              created_at: { type: :string, format: 'date-time' },
              updated_at: { type: :string, format: 'date-time' }
            }
          }

        run_test!
      end
    end

    post 'Save a book to library' do
      tags 'Books'
      consumes 'application/json'
      produces 'application/json'
      
      parameter name: :book_params, in: :body, schema: {
        type: :object,
        properties: {
          isbn: { type: :string, example: '9780451524935' }
        },
        required: ['isbn']
      }

      response '201', 'book created' do
        let(:book_params) { { isbn: '9780451524935' } }
        run_test!
      end

      response '404', 'book not found in API' do
        let(:book_params) { { isbn: '9999999999999' } }
        run_test!
      end
    end
  end

  path '/api/v1/books/{id}' do
    parameter name: :id, in: :path, type: :integer

    get 'Get a specific book' do
      tags 'Books'
      produces 'application/json'

      response '200', 'book found' do
        schema type: :object,
          properties: {
            id: { type: :integer },
            isbn: { type: :string },
            title: { type: :string },
            publication_year: { type: :integer, nullable: true },
            number_of_pages: { type: :integer, nullable: true },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          }

        let(:id) { create(:book).id }
        run_test!
      end

      response '404', 'book not found' do
        let(:id) { 99999 }
        run_test!
      end
    end

    delete 'Delete a book' do
      tags 'Books'
      produces 'application/json'

      response '200', 'book deleted' do
        let(:id) { create(:book).id }
        run_test!
      end

      response '404', 'book not found' do
        let(:id) { 99999 }
        run_test!
      end
    end
  end
end
