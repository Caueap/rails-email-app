# 📧 Newsletter API

A modern Ruby on Rails 8 API application for managing email newsletters with JWT authentication, background job processing, and automated email delivery.

## ✨ Features

- **🔐 JWT Authentication**: Secure user registration and login
- **📰 Newsletter Management**: Create, edit, schedule, and send newsletters
- **📧 Automated Email System**: Welcome emails, login notifications, and newsletters
- **⏰ Scheduled Sending**: Schedule newsletters for future delivery
- **👥 Subscription Management**: User subscriptions with unsubscribe functionality
- **🔄 Background Processing**: Sidekiq with cron jobs for reliable email delivery
- **🎯 Email Provider Integration**: SendGrid SMTP with fallback options

## 🛠️ Tech Stack

- **Ruby**: 3.4.5 with YJIT
- **Rails**: 8.0.2
- **Database**: PostgreSQL
- **Background Jobs**: Sidekiq + sidekiq-cron
- **Cache/Queue**: Redis
- **Authentication**: JWT (JSON Web Tokens)
- **Email Provider**: SendGrid (configurable)

## 🚀 Quick Start

### Prerequisites

- Ruby 3.4+
- Rails 8.0+
- PostgreSQL
- Redis
- SendGrid account (free tier available)

### Installation

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd rails-email-app
   ```

2. **Install dependencies**

   ```bash
   bundle install
   ```

3. **Setup environment variables**

   Create a `.env` file in the project root:

   ```bash
   # Database
   DATABASE_USERNAME=your_postgres_username
   DATABASE_PASSWORD=your_postgres_password
   POSTGRES_HOST=localhost
   POSTGRES_PORT=5432

   # SendGrid Email
   SENDGRID_API_KEY=SG.your_sendgrid_api_key_here
   SENDGRID_FROM_EMAIL=your-verified-email@domain.com

   # Redis (required for Sidekiq background jobs)
   REDIS_URL=redis://localhost:6379/0
   ```

4. **Setup database**

   ```bash
   rails db:create
   rails db:migrate
   ```

5. **Start required services**

   **Terminal 1 - Redis:**

   ```bash
   redis-server
   ```

   **Terminal 2 - Sidekiq (Background Jobs):**

   ```bash
   bundle exec sidekiq
   ```

   **Terminal 3 - Rails Server:**

   ```bash
   rails server
   ```

## 📧 SendGrid Email Setup

### Step 1: Create SendGrid Account

1. Go to [https://sendgrid.com/](https://sendgrid.com/)
2. Sign up for free (100 emails/day forever)
3. Verify your email address

### Step 2: Get API Key

1. In SendGrid dashboard: **Settings** → **API Keys**
2. Click **"Create API Key"**
3. Choose **"Full Access"**
4. Copy the API key immediately

### Step 3: Verify Sender Email

1. Go to **Settings** → **Sender Authentication**
2. Click **"Verify a Single Sender"**
3. Enter your "from" email address
4. Complete verification via email

### Step 4: Test Email Delivery

```bash
# Test signup with email delivery
curl -X POST http://localhost:3000/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "user": {
      "email": "test@example.com",
      "password": "password123",
      "password_confirmation": "password123"
    }
  }'
```

Check your email (including spam folder) for the welcome email!

## 📖 API Documentation

### Base URL

```
http://localhost:3000
```

### Authentication

All endpoints except `/`, `/auth/signup`, `/auth/login`, and `/unsubscribe` require JWT authentication.

Include the JWT token in the Authorization header:

```
Authorization: Bearer <your_jwt_token>
```

### 🔐 Authentication Endpoints

#### Register New User

```http
POST /auth/signup
Content-Type: application/json

{
  "user": {
    "email": "user@example.com",
    "password": "password123",
    "password_confirmation": "password123"
  }
}
```

**Response:**

```json
{
  "status": {
    "code": 201,
    "message": "User created successfully."
  },
  "data": {
    "user": {
      "id": 1,
      "email": "user@example.com",
      "created_at": "2025-01-01T00:00:00.000Z"
    },
    "token": "eyJhbGciOiJIUzI1NiJ9..."
  }
}
```

#### Login

```http
POST /auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}
```

#### Logout

```http
DELETE /auth/logout
Authorization: Bearer <token>
```

### 📰 Newsletter Endpoints

#### Get All Newsletters

```http
GET /newsletters
Authorization: Bearer <token>
```

#### Get Specific Newsletter

```http
GET /newsletters/:id
Authorization: Bearer <token>
```

#### Create Newsletter

```http
POST /newsletters
Authorization: Bearer <token>
Content-Type: application/json

{
  "newsletter": {
    "title": "My Awesome Newsletter",
    "content": "<h1>Welcome!</h1><p>This is the newsletter content...</p>",
    "status": "draft"
  }
}
```

#### Update Newsletter

```http
PUT /newsletters/:id
Authorization: Bearer <token>
Content-Type: application/json

{
  "newsletter": {
    "title": "Updated Newsletter",
    "content": "Updated content...",
    "status": "scheduled"
  }
}
```

#### Send Newsletter Immediately

```http
POST /newsletters/:id/send_newsletter
Authorization: Bearer <token>
```

#### Schedule Newsletter

```http
POST /newsletters/:id/schedule
Authorization: Bearer <token>
Content-Type: application/json

{
  "scheduled_at": "2025-12-25T10:00:00Z"
}
```

#### Delete Newsletter

```http
DELETE /newsletters/:id
Authorization: Bearer <token>
```

### 👥 Subscription Endpoints

#### Subscribe to Newsletter

```http
POST /subscriptions
Authorization: Bearer <token>
Content-Type: application/json

{
  "newsletter_id": 1
}
```

#### Unsubscribe (Authenticated)

```http
DELETE /subscriptions/:newsletter_id
Authorization: Bearer <token>
```

#### Unsubscribe via Email Link

```http
GET /unsubscribe?user=1&newsletter=1
```

### 🏠 Public Endpoints

#### Homepage/API Info

```http
GET /
```

Returns welcome message and latest 5 published newsletters (no authentication required).

## 🔄 Email System Flow

### Welcome Email Flow

1. **User signs up** → `POST /auth/signup`
2. **User model callback** → `after_create :send_welcome_email`
3. **Background job queued** → `SendWelcomeEmailJob.perform_later`
4. **Email sent** → `WelcomeMailer.welcome_email`

### Login Notification Flow

1. **User logs in** → `POST /auth/login`
2. **Controller action** → `SendLoginEmailJob.perform_later`
3. **Background job processes** → Login notification email sent

### Newsletter Sending Flow

1. **Newsletter created** → Status: `draft`
2. **Choose sending method:**
   - **Immediate**: `POST /newsletters/:id/send_newsletter`
   - **Scheduled**: `POST /newsletters/:id/schedule`
3. **Background processing:**
   - **Immediate**: `SendNewsletterJob` runs immediately
   - **Scheduled**: `ProcessScheduledNewslettersJob` (cron) checks every 5 minutes
4. **Email delivery** → Sent to all active subscribers

## ⚙️ Background Jobs

### Job Types

- **`SendWelcomeEmailJob`**: Welcome emails for new users
- **`SendLoginEmailJob`**: Login notification emails
- **`SendNewsletterJob`**: Newsletter delivery to subscribers
- **`ProcessScheduledNewslettersJob`**: Cron job (every 5 minutes) to process scheduled newsletters

### Monitoring Jobs

Sidekiq provides excellent monitoring. You can:

- Watch job processing in the terminal where Sidekiq is running
- Install `sidekiq-web` gem for a web interface at `http://localhost:4567`

## 📊 Newsletter States

- **`draft`**: Being created/edited
- **`scheduled`**: Set to send at a future time
- **`sent`**: Already delivered to subscribers

## 🔧 Development

### Running Tests

```bash
rails test
```

### Database Operations

```bash
# Reset database
rails db:drop db:create db:migrate

# Check migration status
rails db:migrate:status

# Rollback migration
rails db:rollback
```

### Debugging

```bash
# Rails console
rails console

# Check newsletter status
Newsletter.find(1).status

# Check active subscribers
User.joins(:subscriptions).where(subscriptions: { unsubscribed_at: nil }).count

# Manual email test
NewsletterMailer.newsletter_email(User.first, Newsletter.first).deliver_now
```

### Environment Configuration

**Development** (default):

- Queue adapter: Sidekiq
- Email delivery: Enabled with SendGrid
- Error reporting: Enabled

**Production**:

- Queue adapter: Solid Queue (Rails 8 built-in)
- Email delivery: SendGrid with production settings
- Host URL: Configurable via `APP_HOST`

## 🚨 Troubleshooting

### Common Issues

1. **"Not enough or too many segments"**

   - JWT token missing or invalid
   - Include `Authorization: Bearer <token>` header

2. **Emails not arriving**

   - Check spam folder
   - Verify SendGrid sender email
   - Check SendGrid Activity dashboard
   - Ensure Sidekiq is running

3. **Database connection errors**

   - Check PostgreSQL is running
   - Verify database credentials in `.env`
   - Run `rails db:create` if database doesn't exist

4. **Redis connection errors**

   - Ensure Redis server is running: `redis-server`
   - Check Redis URL in environment variables

5. **Scheduled newsletters not sending**
   - Ensure Sidekiq is running with cron jobs
   - Check newsletter status is `scheduled`
   - Verify `scheduled_at` time has passed

### Logs to Check

- **Rails logs**: `tail -f log/development.log`
- **Sidekiq terminal**: Job processing and errors
- **SendGrid dashboard**: Email delivery status

## 🎯 Alternative Email Providers

### Mailgun

```ruby
# config/environments/development.rb
config.action_mailer.smtp_settings = {
  address: 'smtp.mailgun.org',
  port: 587,
  domain: ENV['MAILGUN_DOMAIN'],
  user_name: ENV['MAILGUN_USERNAME'],
  password: ENV['MAILGUN_PASSWORD'],
  authentication: 'plain'
}
```

### Postmark

```ruby
# config/environments/development.rb
config.action_mailer.smtp_settings = {
  address: 'smtp.postmarkapp.com',
  port: 587,
  domain: 'localhost',
  user_name: ENV['POSTMARK_API_TOKEN'],
  password: ENV['POSTMARK_API_TOKEN'],
  authentication: 'plain'
}
```

## 📝 Example Usage

### Complete Workflow Example

```bash
# 1. Register user
curl -X POST http://localhost:3000/auth/signup \
  -H "Content-Type: application/json" \
  -d '{"user": {"email": "test@example.com", "password": "password123", "password_confirmation": "password123"}}'

# Save the token from response

# 2. Create newsletter
curl -X POST http://localhost:3000/newsletters \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <token>" \
  -d '{"newsletter": {"title": "My First Newsletter", "content": "<h1>Hello World!</h1>"}}'

# 3. Subscribe to newsletter
curl -X POST http://localhost:3000/subscriptions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <token>" \
  -d '{"newsletter_id": 1}'

# 4. Send newsletter immediately
curl -X POST http://localhost:3000/newsletters/1/send_newsletter \
  -H "Authorization: Bearer <token>"

# 5. Check your email! 📧
```

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

---

**🎉 You're all set!** Your newsletter API is ready to send beautiful emails to your subscribers. Happy coding! 🚀
