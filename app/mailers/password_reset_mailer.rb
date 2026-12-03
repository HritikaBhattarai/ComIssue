
# PasswordResetMailer handles emails related to password recovery.
class PasswordResetMailer < ApplicationMailer

  # Prepares the password reset email for the specified user.
  # Receives the user account and the original reset token.
  def reset_password_email(user, token)

    # Makes the user's details available in the email template.
    @user = user

    # Makes the original reset token available in the email template.
    # This token is sent to the user, while only its digest is stored in the database.
    @token = token

    # Sets the recipient and subject of the email.
    mail(
      to: @user.email,
      subject: "ComIssue - Password Reset Instructions"
    )
  end
end
