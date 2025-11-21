require 'rails_helper'

RSpec.describe OpenLibrary::BookSearchService, type: :service do
  let(:client) { instance_double(OpenLibrary::Client) }
  let(:service) { described_class.new(client: client) }

  describe '#search_by_isbn' do
    let(:api_response) do
      {
        'title' => 'Slow reading',
        'publish_date' => '2009',
        'number_of_pages' => 80,
        'isbn_13' => ['9780980200447']
      }
    end

    context 'with valid ISBN' do
      before do
        allow(client).to receive(:fetch_book_by_isbn)
          .with('9780980200447')
          .and_return(api_response)
      end

      it 'returns parsed book data' do
        result = service.search_by_isbn('978-0-9802004-4-7')
        
        expect(result).to eq({
          isbn: '9780980200447',
          title: 'Slow reading',
          publication_year: 2009,
          number_of_pages: 80,
          raw_data: api_response
        })
      end

      it 'normalizes ISBN before searching' do
        service.search_by_isbn('978-0-9802004-4-7')
        
        expect(client).to have_received(:fetch_book_by_isbn).with('9780980200447')
      end
    end

    context 'when book is not found' do
      before do
        allow(client).to receive(:fetch_book_by_isbn).and_return(nil)
      end

      it 'raises BookNotFoundError' do
        expect {
          service.search_by_isbn('9999999999999')
        }.to raise_error(described_class::BookNotFoundError, /not found/)
      end
    end

    context 'with invalid ISBN format' do
      it 'raises InvalidIsbnError for empty ISBN' do
        expect {
          service.search_by_isbn('')
        }.to raise_error(described_class::InvalidIsbnError, /empty/)
      end

      it 'raises InvalidIsbnError for short ISBN' do
        expect {
          service.search_by_isbn('12345')
        }.to raise_error(described_class::InvalidIsbnError, /format/)
      end

      it 'raises InvalidIsbnError for invalid characters (letters only)' do
        expect {
          service.search_by_isbn('abcdefghij')
        }.to raise_error(described_class::InvalidIsbnError, /empty/)
      end
    end

    context 'when extracting publication year' do
      it 'extracts year from various date formats' do
        [
          ['2009', 2009],
          ['January 2009', 2009],
          ['2009-01-01', 2009],
          ['Published in 2009', 2009]
        ].each do |date_string, expected_year|
          allow(client).to receive(:fetch_book_by_isbn)
            .and_return(api_response.merge('publish_date' => date_string))
          
          result = service.search_by_isbn('9780980200447')
          expect(result[:publication_year]).to eq(expected_year)
        end
      end

      it 'returns nil when no date is present' do
        allow(client).to receive(:fetch_book_by_isbn)
          .and_return(api_response.except('publish_date'))
        
        result = service.search_by_isbn('9780980200447')
        expect(result[:publication_year]).to be_nil
      end
    end

    context 'when extracting title' do
      it 'uses title field when available' do
        allow(client).to receive(:fetch_book_by_isbn)
          .and_return(api_response)
        
        result = service.search_by_isbn('9780980200447')
        expect(result[:title]).to eq('Slow reading')
      end

      it 'uses full_title as fallback' do
        allow(client).to receive(:fetch_book_by_isbn)
          .and_return(api_response.except('title').merge('full_title' => 'Full Title'))
        
        result = service.search_by_isbn('9780980200447')
        expect(result[:title]).to eq('Full Title')
      end

      it 'uses Unknown Title when no title fields are present' do
        allow(client).to receive(:fetch_book_by_isbn)
          .and_return(api_response.except('title'))
        
        result = service.search_by_isbn('9780980200447')
        expect(result[:title]).to eq('Unknown Title')
      end
    end

    context 'when extracting number of pages' do
      it 'returns integer value' do
        allow(client).to receive(:fetch_book_by_isbn)
          .and_return(api_response.merge('number_of_pages' => '150'))
        
        result = service.search_by_isbn('9780980200447')
        expect(result[:number_of_pages]).to eq(150)
      end

      it 'returns nil when not present' do
        allow(client).to receive(:fetch_book_by_isbn)
          .and_return(api_response.except('number_of_pages'))
        
        result = service.search_by_isbn('9780980200447')
        expect(result[:number_of_pages]).to be_nil
      end
    end
  end
end

