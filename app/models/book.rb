class Book < ApplicationRecord
  # Validations
  validates :isbn, presence: true, uniqueness: true
  validates :title, presence: true
  validates :raw_data, presence: true

  # Normalize ISBN before validation
  before_validation :normalize_isbn

  private

  def normalize_isbn
    self.isbn = isbn.to_s.gsub(/[^0-9X]/i, '') if isbn.present?
  end
end

