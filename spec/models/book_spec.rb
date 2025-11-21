require 'rails_helper'

RSpec.describe Book, type: :model do
  describe 'validations' do
    subject { build(:book) }

    it { should validate_presence_of(:isbn) }
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:raw_data) }
    
    it 'validates uniqueness of normalized ISBN' do
      create(:book, isbn: '9780306406157')
      duplicate_book = build(:book, isbn: '9780306406157')
      
      expect(duplicate_book).not_to be_valid
      expect(duplicate_book.errors[:isbn]).to include('has already been taken')
    end
  end

  describe 'database columns' do
    it { should have_db_column(:isbn).of_type(:string) }
    it { should have_db_column(:title).of_type(:string) }
    it { should have_db_column(:publication_year).of_type(:integer) }
    it { should have_db_column(:number_of_pages).of_type(:integer) }
    it { should have_db_column(:raw_data).of_type(:jsonb) }
  end

  describe '#normalize_isbn' do
    it 'removes non-alphanumeric characters from ISBN' do
      book = build(:book, isbn: '978-0-306-40615-7')
      book.valid?
      expect(book.isbn).to eq('9780306406157')
    end

    it 'preserves X in ISBN-10' do
      book = build(:book, isbn: '043942089X')
      book.valid?
      expect(book.isbn).to eq('043942089X')
    end

    it 'handles ISBN with spaces' do
      book = build(:book, isbn: '978 0 306 40615 7')
      book.valid?
      expect(book.isbn).to eq('9780306406157')
    end
  end

  describe 'uniqueness' do
    it 'does not allow duplicate ISBNs' do
      create(:book, isbn: '9780306406157')
      duplicate_book = build(:book, isbn: '978-0-306-40615-7')
      
      expect(duplicate_book).not_to be_valid
      expect(duplicate_book.errors[:isbn]).to include('has already been taken')
    end
  end
end

