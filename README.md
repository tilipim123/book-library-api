# Book Library API

Ruby on Rails application for searching and managing books using the Open Library API.

## Requirements

- Ruby 3.1.6
- Rails 6.1.7
- PostgreSQL

## Setup

```bash
# Install dependencies
bundle install

# Setup database
rails db:create
rails db:migrate

# Start server
rails server -p 3000
```

## Usage

### Web Interface

Open your browser at `http://localhost:3000`

### API Documentation (Swagger)

Interactive API documentation available at:

**`http://localhost:3000/api-docs`**

The Swagger UI provides:
- Complete API endpoint documentation
- Interactive testing interface
- Request/response examples
- Schema definitions

### API Endpoints

**Search Book** (without saving)
```bash
curl -X POST http://localhost:3000/api/v1/books/search \
  -H "Content-Type: application/json" \
  -d '{"isbn":"9780451524935"}'
```

**Save Book**
```bash
curl -X POST http://localhost:3000/api/v1/books \
  -H "Content-Type: application/json" \
  -d '{"isbn":"9780451524935"}'
```

**List All Books**
```bash
curl http://localhost:3000/api/v1/books
```

**Get Book by ID**
```bash
curl http://localhost:3000/api/v1/books/1
```

**Delete Book**
```bash
curl -X DELETE http://localhost:3000/api/v1/books/1
```

## Testing

```bash
# Run all tests
bundle exec rspec

# Run with coverage report
bundle exec rspec
open coverage/index.html

# Generate Swagger documentation
rake rswag:specs:swaggerize
```

## Test ISBNs

- `9780451524935` - 1984 (George Orwell)
- `9780980200447` - Slow Reading
- `9780061120084` - To Kill a Mockingbird
- `9780140328721` - Fantastic Mr. Fox

## Project Structure

```
app/
├── controllers/
│   ├── api/v1/          # API endpoints
│   └── web/             # Web interface
├── models/              # Data models
├── services/            # Business logic
│   └── open_library/    # External API integration
└── views/               # HTML views

spec/                    # Test suite
swagger/                 # API documentation
```

## API Documentation

Access the interactive Swagger documentation:
- **Development**: http://localhost:3000/api-docs
- **Format**: OpenAPI 3.0.1

## License

MIT
