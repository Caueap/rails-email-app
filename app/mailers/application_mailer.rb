class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch('SENDGRID_FROM_EMAIL', 'noreply@yourdomain.com')
  layout "mailer"
end
