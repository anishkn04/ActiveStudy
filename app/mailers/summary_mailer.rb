class SummaryMailer < ApplicationMailer
  def send_summary(user, activity_summary)
    @user = user
    @activity_summary = activity_summary
    mail(to: @user.email, subject: "Your Weekly Summary")
  end
end
