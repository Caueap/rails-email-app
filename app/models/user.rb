class User < ApplicationRecord
  has_secure_password

  has_many :subscriptions, dependent: :destroy
  has_many :newsletters, through: :subscriptions

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }

  after_create :send_welcome_email

  def subscribed_to?(newsletter)
    subscriptions.active.exists?(newsletter: newsletter)
  end

  def subscribe_to(newsletter)
    subscriptions.create(newsletter: newsletter, subscribed_at: Time.current)
  end

  def unsubscribe_from(newsletter)
    subscription = subscriptions.find_by(newsletter: newsletter)
    subscription&.update(unsubscribed_at: Time.current)
  end

  private

  def send_welcome_email
    SendWelcomeEmailJob.perform_later(self)
  end
end
