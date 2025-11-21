require 'rails_helper'

RSpec.configure do |config|
  config.openapi_root = Rails.root.join('swagger').to_s

  config.openapi_specs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'Book Library API',
        version: 'v1',
        description: 'API for searching and managing books using Open Library',
        contact: {
          name: 'API Support'
        }
      },
      paths: {},
      servers: [
        {
          url: 'http://localhost:3000',
          description: 'Development server'
        }
      ],
      components: {
        schemas: {
          Book: {
            type: :object,
            properties: {
              id: { type: :integer },
              isbn: { type: :string },
              title: { type: :string },
              publication_year: { type: :integer, nullable: true },
              number_of_pages: { type: :integer, nullable: true },
              created_at: { type: :string, format: 'date-time' },
              updated_at: { type: :string, format: 'date-time' }
            },
            required: ['id', 'isbn', 'title']
          },
          BookSearch: {
            type: :object,
            properties: {
              isbn: { type: :string },
              title: { type: :string },
              publication_year: { type: :integer, nullable: true },
              number_of_pages: { type: :integer, nullable: true },
              raw_data: { type: :object }
            }
          },
          Error: {
            type: :object,
            properties: {
              error: { type: :string },
              message: { type: :string }
            }
          }
        }
      }
    }
  }

  config.openapi_format = :yaml
end
