require 'rails_helper'

RSpec.describe OpenLibrary::BookCreatorService, type: :service do
  let(:search_service) { instance_double(OpenLibrary::BookSearchService) }
  let(:service) { described_class.new(search_service: search_service) }

  let(:book_data) do
    {
      isbn: '9780980200447',
      title: 'Slow reading',
      publication_year: 2009,
      number_of_pages: 80,
      raw_data: {
        'title' => 'Slow reading',
        'publish_date' => '2009',
        'number_of_pages' => 80
      }
    }
  end

  describe '#create_from_isbn' do
    context 'when book data is successfully retrieved' do
      before do
        allow(search_service).to receive(:search_by_isbn)
          .with('9780980200447')
          .and_return(book_data)
      end

      it 'creates a new book' do
        expect {
          service.create_from_isbn('9780980200447')
        }.to change(Book, :count).by(1)
      end

      it 'returns success with book data' do
        result = service.create_from_isbn('9780980200447')
        
        expect(result[:success]).to be true
        expect(result[:book]).to be_a(Book)
        expect(result[:book].isbn).to eq('9780980200447')
        expect(result[:book].title).to eq('Slow reading')
      end

      context 'when book already exists' do
        let!(:existing_book) { create(:book, isbn: '9780980200447', title: 'Old Title') }

        it 'does not create a duplicate' do
          expect {
            service.create_from_isbn('9780980200447')
          }.not_to change(Book, :count)
        end

        it 'updates the existing book' do
          result = service.create_from_isbn('9780980200447')
          
          existing_book.reload
          expect(existing_book.title).to eq('Slow reading')
          expect(result[:success]).to be true
        end
      end
    end

    context 'when book is not found' do
      before do
        allow(search_service).to receive(:search_by_isbn)
          .and_raise(OpenLibrary::BookSearchService::BookNotFoundError.new('Not found'))
      end

      it 'returns error response' do
        result = service.create_from_isbn('9999999999999')
        
        expect(result[:success]).to be false
        expect(result[:error]).to eq(:not_found)
        expect(result[:message]).to include('Not found')
      end

      it 'does not create a book' do
        expect {
          service.create_from_isbn('9999999999999')
        }.not_to change(Book, :count)
      end
    end

    context 'when ISBN is invalid' do
      before do
        allow(search_service).to receive(:search_by_isbn)
          .and_raise(OpenLibrary::BookSearchService::InvalidIsbnError.new('Invalid'))
      end

      it 'returns error response' do
        result = service.create_from_isbn('invalid')
        
        expect(result[:success]).to be false
        expect(result[:error]).to eq(:invalid_isbn)
        expect(result[:message]).to include('Invalid')
      end
    end

    context 'when API connection fails' do
      before do
        allow(search_service).to receive(:search_by_isbn)
          .and_raise(OpenLibrary::BookSearchService::ApiConnectionError.new('Connection error'))
      end

      it 'returns error response' do
        result = service.create_from_isbn('9780980200447')
        
        expect(result[:success]).to be false
        expect(result[:error]).to eq(:api_error)
        expect(result[:message]).to include('Connection error')
      end
    end

    context 'when book validation fails' do
      before do
        allow(search_service).to receive(:search_by_isbn)
          .and_return(book_data.merge(title: nil))
      end

      it 'returns validation errors' do
        result = service.create_from_isbn('9780980200447')
        
        expect(result[:success]).to be false
        expect(result[:errors]).to be_present
      end
    end
  end
end

