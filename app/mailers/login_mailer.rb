class LoginMailer < ApplicationMailer
  def login_email(user)
    @user = user
    @url = root_url
    @login_time = Time.current.strftime("%B %d, %Y at %I:%M %p")
    
    mail(
      to: @user.email,
      subject: "Login Notification - Newsletter App"
    )
  end
end
