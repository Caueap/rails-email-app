# 📧 Email Provider Setup Guide

Your application is now configured to send emails via **SendGrid**. Here's how to complete the setup:

## 🚀 **Step 1: Create SendGrid Account**

1. Go to **[https://sendgrid.com/](https://sendgrid.com/)**
2. Click **"Start for Free"**
3. Sign up with your email
4. Verify your email address
5. Complete the onboarding process

**Free Tier**: 100 emails/day forever (perfect for development and small apps)

## 🔑 **Step 2: Get Your API Key**

1. In SendGrid dashboard, go to **Settings** → **API Keys**
2. Click **"Create API Key"**
3. Choose **"Full Access"** (or "Restricted Access" with Mail Send permissions)
4. Name it: `Newsletter App` or similar
5. **Copy the API key immediately** (you won't see it again!)

## ✅ **Step 3: Verify Your Sender Email**

**Important**: SendGrid requires sender verification for free accounts.

1. Go to **Settings** → **Sender Authentication**
2. Click **"Verify a Single Sender"**
3. Enter the email you want to send FROM (e.g., `noreply@yourapp.com` or your personal email)
4. Fill out the form completely
5. Check your email and click the verification link

## 🔧 **Step 4: Set Environment Variables**

Create a `.env` file in your project root or export these variables:

```bash
# Replace with your actual values
export SENDGRID_API_KEY="SG.your_actual_api_key_here"
export SENDGRID_FROM_EMAIL="your-verified-email@domain.com"
```

**Example:**
```bash
export SENDGRID_API_KEY="SG.abcd1234efgh5678.xyz789..."
export SENDGRID_FROM_EMAIL="noreply@myapp.com"
```

## 🧪 **Step 5: Test Email Sending**

1. Start your Rails server: `rails server`
2. Start Sidekiq (in another terminal): `bundle exec sidekiq`
3. Test signup via API:

```bash
curl -X POST http://localhost:3000/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "user": {
      "email": "your-test-email@gmail.com",
      "password": "password123",
      "password_confirmation": "password123"
    }
  }'
```

4. Check your email inbox (including spam folder)
5. Check SendGrid dashboard → Activity for delivery status

## 📊 **Step 6: Monitor Email Delivery**

In SendGrid dashboard:
- **Activity** → See all sent emails and their status
- **Statistics** → View delivery rates, opens, clicks
- **Suppressions** → Manage bounces and unsubscribes

## 🔧 **Configuration Details**

Your app is now configured with:

### **Development Environment**
- SMTP server: `smtp.sendgrid.net:587`
- Authentication: API key
- From address: Environment variable
- Error reporting: Enabled

### **Production Environment**
- Same SMTP configuration
- Host URL: Configurable via `APP_HOST` environment variable
- All delivery errors will be raised

## 🚨 **Troubleshooting**

### **Common Issues:**

1. **"Authentication failed"**
   - Check your API key is correct
   - Ensure no extra spaces in environment variable

2. **"From address not verified"**
   - Complete sender verification in SendGrid dashboard
   - Use the exact email address you verified

3. **Emails not arriving**
   - Check spam folder
   - Check SendGrid Activity dashboard
   - Verify Sidekiq is running for background jobs

4. **"Connection refused"**
   - Check internet connection
   - Verify SMTP settings (port 587, STARTTLS enabled)

### **Testing Commands:**

```bash
# Check if environment variables are set
echo $SENDGRID_API_KEY
echo $SENDGRID_FROM_EMAIL

# Test Rails console
rails console
> WelcomeMailer.welcome_email(User.first).deliver_now

# Check Sidekiq jobs
# Visit http://localhost:4567 (if sidekiq-web is installed)
```

## 🎯 **Alternative Providers**

If you prefer different providers, here are the SMTP settings:

### **Mailgun**
```ruby
config.action_mailer.smtp_settings = {
  address: 'smtp.mailgun.org',
  port: 587,
  domain: ENV['MAILGUN_DOMAIN'],
  user_name: ENV['MAILGUN_USERNAME'],
  password: ENV['MAILGUN_PASSWORD'],
  authentication: 'plain'
}
```

### **Postmark**
```ruby
config.action_mailer.smtp_settings = {
  address: 'smtp.postmarkapp.com',
  port: 587,
  domain: 'localhost',
  user_name: ENV['POSTMARK_API_TOKEN'],
  password: ENV['POSTMARK_API_TOKEN'],
  authentication: 'plain'
}
```

## ✨ **You're All Set!**

Once you complete these steps, your welcome emails will be delivered to users' Gmail inboxes (or any email provider) when they sign up for your newsletter app!

The complete flow will be:
**User Signs Up** → **Background Job** → **SendGrid** → **User's Gmail Inbox** ✅