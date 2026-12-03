
# UsersController handles profile and password management
# for the currently logged-in user.
class Api::V1::UsersController < Api::BaseController

  # GET /api/v1/me
  # Retrieves the profile of the currently logged-in user.
  def me

    render json: {
      message: "Current user retrieved successfully!",
      user: {
        id: @current_user.id,
        name: @current_user.name,
        email: @current_user.email,
        role: @current_user.role
      }
    }, status: :ok
  end


  # PATCH /api/v1/profile
  # Updates the name and email of the logged-in user.
  def update

    # Update the user with permitted parameters.
    if @current_user.update(user_params)
      render json: {
        message: "Profile updated successfully!",
        user: {
          id: @current_user.id,
          name: @current_user.name,
          email: @current_user.email,
          role: @current_user.role
        }
      }, status: :ok

    # Return validation errors if the update fails.
    else
      render json: {
        errors: @current_user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end


  # PATCH /api/v1/change_password
  # Allows the logged-in user to change their password.
  def change_password

    # Check whether the current password has been provided.
    if params[:current_password].blank?
      return render json: {
        message: "Current password is required"
      }, status: :unprocessable_entity
    end

    # Check whether the new password has been provided.
    if params[:new_password].blank?
      return render json: {
        message: "New password is required"
      }, status: :unprocessable_entity
    end

    # Check whether password confirmation has been provided.
    if params[:password_confirmation].blank?
      return render json: {
        message: "Password confirmation is required"
      }, status: :unprocessable_entity
    end

    # Verify that the current password is correct.
    unless @current_user.authenticate(params[:current_password])
      return render json: {
        message: "Current password is incorrect"
      }, status: :unprocessable_entity
    end

    # Check whether the new password and confirmation match.
    if params[:new_password] != params[:password_confirmation]
      return render json: {
        message: "New password and confirmation do not match"
      }, status: :unprocessable_entity
    end

    # Update the password and invalidate the existing login token.
    if @current_user.update(
      password: params[:new_password],
      password_confirmation: params[:password_confirmation],
      auth_token_digest: nil,
      token_expires_at: nil
    )

      # Ask the user to log in again using the new password.
      render json: {
        message: "Password changed successfully. Please log in again."
      }, status: :ok

    # Return password validation errors if the update fails.
    else
      render json: {
        errors: @current_user.errors.full_messages
      }, status: :unprocessable_entity
    end

  end


  private


  # Permit only name and email for profile updates.
  # Users cannot change their own role through this endpoint.
  def user_params
    params.permit(:name, :email)
  end

end
