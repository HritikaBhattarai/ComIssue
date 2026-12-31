
# SessionsController handles user login and logout.
class Api::V1::SessionsController < Api::BaseController

  # Allows users to log in without an existing authentication token.
  # Authentication is skipped only for the create action.
  skip_before_action :authenticate_user!, only: [:create]

  # POST /api/v1/login
  def create

    # Finds the user account using the email received from Postman.
    user = User.find_by(email: params[:email])

    # Checks whether the user exists and the submitted password is correct.
    if user && user.active? && user.authenticate(params[:password])

      # Generates a random authentication token for the user.
      token = SecureRandom.hex(32)

      # Stores the SHA256 digest of the token and sets its expiry time.
      # The original token is not stored in the database.
      unless user.update(
        auth_token_digest: Digest::SHA256.hexdigest(token),
        token_expires_at: 24.hours.from_now
      )

        # Returns an error if the login session cannot be saved.
        return render json: {
          message: "Could not create login session",
          errors: user.errors.full_messages
        }, status: :unprocessable_entity
      end

      # Returns the user details and original authentication token.
      # The client must use this token in the Authorization header
      # when accessing protected API endpoints.
      render json: {
        message: "Login successful!",
        user: {
          id: user.id,
          name: user.name,
          email: user.email,
          role: user.role
        },
        token: token
      }, status: :ok

    else

      # Returns an authentication error if the email or password is incorrect.
      render json: {
        message: "Invalid email or password"
      }, status: :unauthorized

    end
  end

  # DELETE /api/v1/logout
  def destroy

    # Invalidates the current login session by clearing the stored token digest
    # and its expiry time.
    if @current_user.update(
      auth_token_digest: nil,
      token_expires_at: nil
    )

      # Returns a success message after logout.
      render json: {
        message: "Logout successful!"
      }, status: :ok

    else

      # Returns an error if the session cannot be invalidated.
      render json: {
        message: "Could not log out"
      }, status: :unprocessable_entity

    end
  end
end
