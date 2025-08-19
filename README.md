# Newsletter API

A Ruby on Rails API application for managing email newsletters with background job processing using Sidekiq.

## Features

- User authentication with Devise
- Newsletter creation, editing, and management
- Background email sending with Sidekiq
- Newsletter scheduling
- User subscription management
- Welcome emails for new users

## Setup

### Prerequisites

- Ruby 3.x
- Rails 8.x
- Redis (for Sidekiq)
- PostgreSQL (for database)

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   bundle install
   ```

3. Set up PostgreSQL:
   ```bash
   # Install PostgreSQL if not already installed
   # Ubuntu/Debian: sudo apt-get install postgresql postgresql-contrib
   # macOS: brew install postgresql
   
   # Create PostgreSQL user (if needed)
   sudo -u postgres createuser -s postgres
   
   # Set up the database:
   rails db:create
   rails db:migrate
   ```

4. Start Redis (required for Sidekiq):
   ```bash
   redis-server
   ```

5. Start Sidekiq in a separate terminal:
   ```bash
   bundle exec sidekiq
   ```

6. Start the Rails server:
   ```bash
   rails server
   ```

## API Endpoints

### Authentication

#### Register a new user
```
POST /users
Content-Type: application/json

{
  "user": {
    "email": "user@example.com",
    "password": "password123",
    "password_confirmation": "password123"
  }
}
```

#### Sign in
```
POST /users/sign_in
Content-Type: application/json

{
  "user": {
    "email": "user@example.com",
    "password": "password123"
  }
}
```

#### Sign out
```
DELETE /users/sign_out
```

### Newsletters

#### Get all newsletters
```
GET /newsletters
Authorization: Bearer <token>
```

#### Get a specific newsletter
```
GET /newsletters/:id
Authorization: Bearer <token>
```

#### Create a newsletter
```
POST /newsletters
Authorization: Bearer <token>
Content-Type: application/json

{
  "newsletter": {
    "title": "My Newsletter",
    "content": "This is the newsletter content",
    "status": "draft",
    "scheduled_at": "2024-01-01T10:00:00Z"
  }
}
```

#### Update a newsletter
```
PUT /newsletters/:id
Authorization: Bearer <token>
Content-Type: application/json

{
  "newsletter": {
    "title": "Updated Newsletter",
    "content": "Updated content",
    "status": "scheduled"
  }
}
```

#### Delete a newsletter
```
DELETE /newsletters/:id
Authorization: Bearer <token>
```

#### Send a newsletter immediately
```
POST /newsletters/:id/send_newsletter
Authorization: Bearer <token>
```

#### Schedule a newsletter
```
POST /newsletters/:id/schedule
Authorization: Bearer <token>
Content-Type: application/json

{
  "scheduled_at": "2024-01-01T10:00:00Z"
}
```

### Subscriptions

#### Subscribe to a newsletter
```
POST /subscriptions
Authorization: Bearer <token>
Content-Type: application/json

{
  "newsletter_id": 1
}
```

#### Unsubscribe from a newsletter
```
DELETE /subscriptions/:id
Authorization: Bearer <token>
```

#### Unsubscribe via email link
```
GET /unsubscribe?user=1&newsletter=1
```

### Home

#### Get API info and latest newsletters
```
GET /
```

## Background Jobs

The application uses Sidekiq for background job processing:

- **SendWelcomeEmailJob**: Sends welcome emails to new users
- **SendNewsletterJob**: Sends newsletters to all active subscribers

## Email Templates

- Welcome emails are sent automatically when users register
- Newsletter emails include unsubscribe links
- All emails are sent asynchronously via Sidekiq

## Development

### Running the application

1. Start Redis:
   ```bash
   redis-server
   ```

2. Start Sidekiq:
   ```bash
   bundle exec sidekiq
   ```

3. Start the Rails server:
   ```bash
   rails server
   ```

### Testing the API

You can test the API using curl or any API client like Postman.

Example curl commands:

```bash
# Register a new user
curl -X POST http://localhost:3000/users \
  -H "Content-Type: application/json" \
  -d '{"user": {"email": "test@example.com", "password": "password123", "password_confirmation": "password123"}}'

# Sign in
curl -X POST http://localhost:3000/users/sign_in \
  -H "Content-Type: application/json" \
  -d '{"user": {"email": "test@example.com", "password": "password123"}}'

# Create a newsletter
curl -X POST http://localhost:3000/newsletters \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <token>" \
  -d '{"newsletter": {"title": "Test Newsletter", "content": "Test content", "status": "draft"}}'
```

## License

This project is open source and available under the MIT License.
