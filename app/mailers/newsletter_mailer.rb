class NewsletterMailer < ApplicationMailer
  def newsletter_email(user, newsletter)
    @user = user
    @newsletter = newsletter
    @unsubscribe_url = unsubscribe_url(@user, @newsletter)
    
    mail(
      to: @user.email,
      subject: @newsletter.title
    )
  end

  private

  def unsubscribe_url(user, newsletter)
    # This will be implemented when the unsubscribe functionality is added
    "#{root_url}unsubscribe?user=#{user.id}&newsletter=#{newsletter.id}"
  end
end
