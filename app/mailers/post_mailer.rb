class PostMailer < ApplicationMailer
  def post_created(user)
    mail(to: user.email,
         subject: "Thanks for your post",
         body: "Your restaurant has been posted. Thank you for using this application.")
  end
end
