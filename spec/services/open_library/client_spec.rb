require 'rails_helper'

RSpec.describe OpenLibrary::Client, type: :service do
  let(:client) { described_class.new }

  describe '#fetch_book_by_isbn' do
    context 'when book exists', vcr: { cassette_name: 'open_library/book_found' } do
      it 'returns book data' do
        result = client.fetch_book_by_isbn('9780980200447')
        
        expect(result).to be_a(Hash)
        expect(result).to have_key(:title)
      end
    end

    context 'when book does not exist' do
      before do
        stub_request(:get, 'https://openlibrary.org/isbn/9999999999999.json')
          .to_return(status: 404)
      end

      it 'returns nil' do
        result = client.fetch_book_by_isbn('9999999999999')
        expect(result).to be_nil
      end
    end

    context 'when API times out' do
      before do
        stub_request(:get, 'https://openlibrary.org/isbn/1234567890.json')
          .to_timeout
      end

      it 'raises ApiConnectionError' do
        expect {
          client.fetch_book_by_isbn('1234567890')
        }.to raise_error(OpenLibrary::Client::ApiConnectionError, /connection/i)
      end
    end

    context 'when API connection fails' do
      before do
        stub_request(:get, 'https://openlibrary.org/isbn/1234567890.json')
          .to_raise(Faraday::ConnectionFailed.new('Connection refused'))
      end

      it 'raises ApiConnectionError' do
        expect {
          client.fetch_book_by_isbn('1234567890')
        }.to raise_error(OpenLibrary::Client::ApiConnectionError, /connection failed/i)
      end
    end

    context 'when API returns unexpected status' do
      before do
        stub_request(:get, 'https://openlibrary.org/isbn/1234567890.json')
          .to_return(status: 500)
      end

      it 'raises ApiConnectionError' do
        expect {
          client.fetch_book_by_isbn('1234567890')
        }.to raise_error(OpenLibrary::Client::ApiConnectionError, /status 500/i)
      end
    end
  end
end

