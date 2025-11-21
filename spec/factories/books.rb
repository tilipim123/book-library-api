FactoryBot.define do
  factory :book do
    isbn { Faker::Code.isbn }
    title { Faker::Book.title }
    publication_year { rand(1900..2024) }
    number_of_pages { rand(100..1000) }
    raw_data do
      {
        'title' => title,
        'publish_date' => publication_year.to_s,
        'number_of_pages' => number_of_pages,
        'isbn_13' => [isbn]
      }
    end
  end
end

