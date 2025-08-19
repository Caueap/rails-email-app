class SendNewsletterJob < ApplicationJob
  queue_as :default

  def perform(newsletter)
    subscribers = newsletter.users.joins(:subscriptions)
                           .where(subscriptions: { unsubscribed_at: nil })

    subscribers.find_each do |user|
      NewsletterMailer.newsletter_email(user, newsletter).deliver_now
    end
  end
end
