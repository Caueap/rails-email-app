class SubscriptionsController < ApplicationController
  skip_before_action :authorize_request, only: [:unsubscribe]
  before_action :authenticate_user!, except: [:unsubscribe]

  def create
    newsletter = Newsletter.find(params[:newsletter_id])
    
    if current_user.subscribe_to(newsletter)
      render json: { message: 'Successfully subscribed to newsletter!' }
    else
      render json: { error: 'Already subscribed to this newsletter.' }, status: :unprocessable_entity
    end
  end

  def destroy
    newsletter = Newsletter.find(params[:id])
    current_user.unsubscribe_from(newsletter)
    render json: { message: 'Successfully unsubscribed from newsletter.' }
  end

  def unsubscribe
    user = User.find(params[:user])
    newsletter = Newsletter.find(params[:newsletter])
    
    user.unsubscribe_from(newsletter)
    render json: { message: 'Successfully unsubscribed from newsletter.' }
  end
end
