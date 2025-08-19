#!/usr/bin/env ruby

require 'net/http'
require 'json'
require 'uri'

class NewsletterAPITester
  def initialize(base_url = 'http://localhost:3000')
    @base_url = base_url
    @token = nil
  end

  def test_api
    puts "🧪 Testing Newsletter API"
    puts "=" * 50

    # Test home endpoint
    puts "\n1. Testing home endpoint..."
    response = get('/')
    puts "Status: #{response.code}"
    puts "Response: #{response.body}"

    # Test user registration
    puts "\n2. Testing user registration..."
    user_data = {
      user: {
        email: "test#{Time.now.to_i}@example.com",
        password: "password123",
        password_confirmation: "password123"
      }
    }
    response = post('/users', user_data)
    puts "Status: #{response.code}"
    puts "Response: #{response.body}"

    # Test user sign in
    puts "\n3. Testing user sign in..."
    sign_in_data = {
      user: {
        email: user_data[:user][:email],
        password: "password123"
      }
    }
    response = post('/users/sign_in', sign_in_data)
    puts "Status: #{response.code}"
    puts "Response: #{response.body}"

    # Extract token from response (you'll need to implement token extraction based on your auth setup)
    # For now, we'll assume the user is authenticated via session

    # Test newsletter creation
    puts "\n4. Testing newsletter creation..."
    newsletter_data = {
      newsletter: {
        title: "Test Newsletter #{Time.now.to_i}",
        content: "This is a test newsletter content.",
        status: "draft"
      }
    }
    response = post('/newsletters', newsletter_data)
    puts "Status: #{response.code}"
    puts "Response: #{response.body}"

    # Test getting all newsletters
    puts "\n5. Testing get all newsletters..."
    response = get('/newsletters')
    puts "Status: #{response.code}"
    puts "Response: #{response.body}"

    puts "\n✅ API testing completed!"
  end

  private

  def get(path)
    uri = URI("#{@base_url}#{path}")
    request = Net::HTTP::Get.new(uri)
    request['Content-Type'] = 'application/json'
    request['Authorization'] = "Bearer #{@token}" if @token
    
    Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == 'https') do |http|
      http.request(request)
    end
  end

  def post(path, data)
    uri = URI("#{@base_url}#{path}")
    request = Net::HTTP::Post.new(uri)
    request['Content-Type'] = 'application/json'
    request['Authorization'] = "Bearer #{@token}" if @token
    request.body = data.to_json
    
    Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == 'https') do |http|
      http.request(request)
    end
  end
end

# Run the test if this script is executed directly
if __FILE__ == $0
  tester = NewsletterAPITester.new
  tester.test_api
end 