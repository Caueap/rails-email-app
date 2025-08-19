class Newsletter < ApplicationRecord
  has_many :subscriptions, dependent: :destroy
  has_many :users, through: :subscriptions

  validates :title, presence: true
  validates :content, presence: true
  validates :status, inclusion: { in: %w[draft scheduled sent] }

  scope :draft, -> { where(status: 'draft') }
  scope :scheduled, -> { where(status: 'scheduled') }
  scope :sent, -> { where(status: 'sent') }
  scope :published, -> { where(status: 'sent') }
  scope :ready_to_send, -> { scheduled.where('scheduled_at <= ?', Time.current) }

  before_create :set_default_status

  def send_newsletter!
    update!(status: 'sent', sent_at: Time.current)
    SendNewsletterJob.perform_later(self)
  end

  def schedule_for(datetime)
    update!(status: 'scheduled', scheduled_at: datetime)
  end

  private

  def set_default_status
    self.status ||= 'draft'
  end
end
