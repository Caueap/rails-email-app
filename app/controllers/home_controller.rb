class HomeController < ApplicationController
  skip_before_action :authorize_request, only: [:index]
  def index
    newsletters = Newsletter.published.limit(5)
    render json: {
      message: "Welcome to Newsletter API",
      latest_newsletters: newsletters.map do |newsletter|
        {
          id: newsletter.id,
          title: newsletter.title,
          content: newsletter.content,
          status: newsletter.status,
          sent_at: newsletter.sent_at,
          created_at: newsletter.created_at
        }
      end
    }
  end
end
