# SendGrid Email Setup Guide

## Step 1: Create SendGrid Account

1. Go to [https://sendgrid.com/](https://sendgrid.com/)
2. Sign up for a free account
3. Verify your email address
4. Complete the account setup

## Step 2: Get API Key

1. In SendGrid dashboard, go to **Settings** → **API Keys**
2. Click **Create API Key**
3. Choose **Full Access** (or **Restricted Access** with Mail Send permissions)
4. Name it something like "Newsletter App"
5. Copy the API key (you won't see it again!)

## Step 3: Verify Sender Identity

For the free tier, you need to verify your sender email:

1. Go to **Settings** → **Sender Authentication**
2. Click **Verify a Single Sender**
3. Enter your email address (this will be the "from" address)
4. Fill out the form and verify via email

## Step 4: Configure Rails Application

Add the API key to your environment variables and update the mailer configuration.

## Step 5: Test Email Sending

Test the configuration by signing up a new user and checking if the welcome email arrives.

## Troubleshooting

- Check SendGrid activity dashboard for delivery status
- Verify sender email is authenticated
- Check spam folder for test emails
- Ensure API key has correct permissions