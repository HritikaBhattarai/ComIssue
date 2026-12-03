
# PasswordResetsController handles forgot-password and reset-password requests.
class Api::V1::PasswordResetsController < Api::BaseController

  # Allows users to request or reset their password without logging in.
  # Authentication is skipped for both create and update actions.
  skip_before_action :authenticate_user!, only: [:create, :update]

  # POST /api/v1/forgot_password
  def create

    # Removes unnecessary spaces and converts the email to lowercase.
    email = params[:email].to_s.strip.downcase

    # Finds the user account without considering email capitalization.
    user = User.find_by("LOWER(email) = ?", email)

    # Generates and emails a reset token only if the account exists.
    if user

      # Generates a random reset token and stores its SHA256 digest.
      token = user.generate_password_reset_token

      # Sends the password reset email containing the original token.
      PasswordResetMailer.reset_password_email(user, token).deliver_now
    end

    # Returns the same response whether the email exists or not.
    # This prevents people from discovering registered email addresses.
    render json: {
      message: "If your email is registered, you will receive password reset instructions."
    }, status: :ok
  end

  # PATCH /api/v1/reset_password
  def update

    # Checks whether the reset token was provided.
    if params[:token].blank?
      return render json: {
        message: "Reset token is required"
      }, status: :unprocessable_entity
    end

    # Checks whether the new password was provided.
    if params[:new_password].blank?
      return render json: {
        message: "New password is required"
      }, status: :unprocessable_entity
    end

    # Checks whether password confirmation was provided.
    if params[:password_confirmation].blank?
      return render json: {
        message: "Password confirmation is required"
      }, status: :unprocessable_entity
    end

    # Converts the submitted reset token into a SHA256 digest.
    # The digest is used to find the matching user in the database.
    digest = Digest::SHA256.hexdigest(params[:token])

    # Finds the user whose stored reset-token digest matches.
    user = User.find_by(reset_password_token_digest: digest)

    # Checks whether the user exists and the reset token is still valid.
    # The User model defines the token validity period as 30 minutes.
    unless user && user.password_reset_token_valid?
      return render json: {
        message: "Invalid or expired reset token"
      }, status: :unprocessable_entity
    end

    # Checks whether the new password matches its confirmation.
    if params[:new_password] != params[:password_confirmation]
      return render json: {
        message: "New password and confirmation do not match"
      }, status: :unprocessable_entity
    end

    # Updates the password and clears the reset-token information.
    # Also invalidates any existing login session.
    if user.update(
      password: params[:new_password],
      password_confirmation: params[:password_confirmation],
      reset_password_token_digest: nil,
      reset_password_sent_at: nil,
      auth_token_digest: nil,
      token_expires_at: nil
    )

      # Returns success and asks the user to log in again.
      render json: {
        message: "Password reset successfully. Please log in again."
      }, status: :ok

    else

      # Returns model validation errors if the password update fails.
      render json: {
        errors: user.errors.full_messages
      }, status: :unprocessable_entity

    end
  end
end
