require 'rails_helper'

RSpec.describe 'Api::V1::Books', type: :request do
  let(:headers) { { 'Content-Type' => 'application/json' } }

  describe 'GET /api/v1/books' do
    context 'when there are books' do
      let!(:books) { create_list(:book, 3) }

      it 'returns all books' do
        get '/api/v1/books', headers: headers

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response.size).to eq(3)
      end

      it 'returns books with correct attributes' do
        get '/api/v1/books', headers: headers

        json_response = JSON.parse(response.body)
        book = json_response.first

        expect(book).to have_key('id')
        expect(book).to have_key('isbn')
        expect(book).to have_key('title')
        expect(book).to have_key('publication_year')
        expect(book).to have_key('number_of_pages')
        expect(book).to have_key('raw_data')
        expect(book).to have_key('created_at')
        expect(book).to have_key('updated_at')
      end
    end

    context 'when there are no books' do
      it 'returns empty array' do
        get '/api/v1/books', headers: headers

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response).to eq([])
      end
    end
  end

  describe 'GET /api/v1/books/:id' do
    let(:book) { create(:book) }

    context 'when book exists' do
      it 'returns the book' do
        get "/api/v1/books/#{book.id}", headers: headers

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response['id']).to eq(book.id)
        expect(json_response['isbn']).to eq(book.isbn)
        expect(json_response['title']).to eq(book.title)
      end
    end

    context 'when book does not exist' do
      it 'returns 404' do
        get '/api/v1/books/999999', headers: headers

        expect(response).to have_http_status(:not_found)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq('Book not found')
      end
    end
  end

  describe 'POST /api/v1/books/search' do
    let(:client) { instance_double(OpenLibrary::Client) }
    let(:api_response) do
      {
        'title' => 'Slow reading',
        'publish_date' => '2009',
        'number_of_pages' => 80,
        'isbn_13' => ['9780980200447']
      }
    end

    before do
      allow(OpenLibrary::Client).to receive(:new).and_return(client)
    end

    context 'with valid ISBN' do
      before do
        allow(client).to receive(:fetch_book_by_isbn)
          .with('9780980200447')
          .and_return(api_response)
      end

      it 'returns book data from API' do
        post '/api/v1/books/search', 
             params: { isbn: '978-0-9802004-4-7' }.to_json,
             headers: headers

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        
        expect(json_response['success']).to be true
        expect(json_response['data']['title']).to eq('Slow reading')
        expect(json_response['data']['isbn']).to eq('9780980200447')
      end
    end

    context 'when ISBN is missing' do
      it 'returns 422' do
        post '/api/v1/books/search', 
             params: {}.to_json,
             headers: headers

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq('ISBN is required')
      end
    end

    context 'when book is not found' do
      before do
        allow(client).to receive(:fetch_book_by_isbn).and_return(nil)
      end

      it 'returns 404' do
        post '/api/v1/books/search',
             params: { isbn: '9999999999999' }.to_json,
             headers: headers

        expect(response).to have_http_status(:not_found)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq('Book not found')
      end
    end

    context 'when ISBN is invalid' do
      it 'returns 422' do
        post '/api/v1/books/search',
             params: { isbn: 'invalid' }.to_json,
             headers: headers

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq('Invalid ISBN')
      end
    end
  end

  describe 'POST /api/v1/books' do
    let(:client) { instance_double(OpenLibrary::Client) }
    let(:api_response) do
      {
        'title' => 'Slow reading',
        'publish_date' => '2009',
        'number_of_pages' => 80,
        'isbn_13' => ['9780980200447']
      }
    end

    before do
      allow(OpenLibrary::Client).to receive(:new).and_return(client)
    end

    context 'with valid ISBN' do
      before do
        allow(client).to receive(:fetch_book_by_isbn)
          .with('9780980200447')
          .and_return(api_response)
      end

      it 'creates a new book' do
        expect {
          post '/api/v1/books',
               params: { isbn: '978-0-9802004-4-7' }.to_json,
               headers: headers
        }.to change(Book, :count).by(1)

        expect(response).to have_http_status(:created)
        json_response = JSON.parse(response.body)
        
        expect(json_response['success']).to be true
        expect(json_response['message']).to eq('Book saved successfully')
        expect(json_response['data']['title']).to eq('Slow reading')
      end

      context 'when book already exists' do
        let!(:existing_book) { create(:book, isbn: '9780980200447') }

        it 'updates the existing book' do
          expect {
            post '/api/v1/books',
                 params: { isbn: '978-0-9802004-4-7' }.to_json,
                 headers: headers
          }.not_to change(Book, :count)

          expect(response).to have_http_status(:created)
        end
      end
    end

    context 'when ISBN is missing' do
      it 'returns 422' do
        post '/api/v1/books',
             params: {}.to_json,
             headers: headers

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq('ISBN is required')
      end
    end

    context 'when book is not found' do
      before do
        allow(client).to receive(:fetch_book_by_isbn).and_return(nil)
      end

      it 'returns 404' do
        post '/api/v1/books',
             params: { isbn: '9999999999999' }.to_json,
             headers: headers

        expect(response).to have_http_status(:not_found)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq('Book not found')
      end
    end
  end

  describe 'DELETE /api/v1/books/:id' do
    let!(:book) { create(:book) }

    context 'when book exists' do
      it 'deletes the book' do
        expect {
          delete "/api/v1/books/#{book.id}", headers: headers
        }.to change(Book, :count).by(-1)

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be true
        expect(json_response['message']).to eq('Book deleted successfully')
      end
    end

    context 'when book does not exist' do
      it 'returns 404' do
        delete '/api/v1/books/999999', headers: headers

        expect(response).to have_http_status(:not_found)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq('Book not found')
      end
    end
  end
end

