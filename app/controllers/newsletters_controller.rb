class NewslettersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_newsletter, only: [:show, :update, :destroy, :send_newsletter, :schedule]

  def index
    newsletters = Newsletter.all.order(created_at: :desc)
    render json: newsletters.map do |newsletter|
      {
        id: newsletter.id,
        title: newsletter.title,
        content: newsletter.content,
        status: newsletter.status,
        scheduled_at: newsletter.scheduled_at,
        sent_at: newsletter.sent_at,
        created_at: newsletter.created_at,
        updated_at: newsletter.updated_at
      }
    end
  end

  def show
    render json: {
      id: @newsletter.id,
      title: @newsletter.title,
      content: @newsletter.content,
      status: @newsletter.status,
      scheduled_at: @newsletter.scheduled_at,
      sent_at: @newsletter.sent_at,
      created_at: @newsletter.created_at,
      updated_at: @newsletter.updated_at
    }
  end

  def create
    newsletter = Newsletter.new(newsletter_params)
    
    if newsletter.save
      render json: {
        id: newsletter.id,
        title: newsletter.title,
        content: newsletter.content,
        status: newsletter.status,
        scheduled_at: newsletter.scheduled_at,
        sent_at: newsletter.sent_at,
        created_at: newsletter.created_at,
        updated_at: newsletter.updated_at
      }, status: :created
    else
      render json: { errors: newsletter.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @newsletter.update(newsletter_params)
      render json: {
        id: @newsletter.id,
        title: @newsletter.title,
        content: @newsletter.content,
        status: @newsletter.status,
        scheduled_at: @newsletter.scheduled_at,
        sent_at: @newsletter.sent_at,
        created_at: @newsletter.created_at,
        updated_at: @newsletter.updated_at
      }
    else
      render json: { errors: @newsletter.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @newsletter.destroy
    render json: { message: 'Newsletter was successfully deleted.' }
  end

  def send_newsletter
    @newsletter.send_newsletter!
    render json: { message: 'Newsletter is being sent to subscribers.' }
  end

  def schedule
    scheduled_at = params[:scheduled_at]
    
    Rails.logger.info "DEBUG: All params: #{params.inspect}"
    Rails.logger.info "DEBUG: scheduled_at param: #{scheduled_at.inspect}"
    
    if scheduled_at.blank?
      render json: { error: 'scheduled_at parameter is required' }, status: :unprocessable_entity
      return
    end
    
    begin
      @newsletter.schedule_for(scheduled_at)
      render json: { message: 'Newsletter scheduled successfully.' }
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  private

  def set_newsletter
    @newsletter = Newsletter.find(params[:id])
  end

  def newsletter_params
    params.require(:newsletter).permit(:title, :content, :scheduled_at, :status)
  end
end
