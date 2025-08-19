class Subscription < ApplicationRecord
  belongs_to :user
  belongs_to :newsletter

  validates :user_id, uniqueness: { scope: :newsletter_id, message: "is already subscribed to this newsletter" }

  scope :active, -> { where(unsubscribed_at: nil) }
  scope :inactive, -> { where.not(unsubscribed_at: nil) }

  def active?
    unsubscribed_at.nil?
  end

  def unsubscribe!
    update!(unsubscribed_at: Time.current)
  end
end
