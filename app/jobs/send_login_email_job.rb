class SendLoginEmailJob < ApplicationJob
  queue_as :default

  def perform(user)
    LoginMailer.login_email(user).deliver_now
  end
end
