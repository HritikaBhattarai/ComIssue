
# RegistrationsController handles public user registration.
class Api::V1::RegistrationsController < Api::BaseController

  # Allows users to register without logging in first.
  # Authentication is skipped only for the create action.
  skip_before_action :authenticate_user!, only: [:create]

  # POST /api/v1/register
  def create

    # Creates a new user using the details sent through Postman.
    # The role is always set to citizen.
    # Users cannot choose their own role during public registration.
    user = User.new(
      name: params[:name],
      email: params[:email],
      password: params[:password],
      role: "citizen"
    )

    # Validates and saves the user in the database.
    if user.save

      # Returns the newly created user with HTTP 201.
      render json: {
        message: "Registration successful!",
        user: {
          id: user.id,
          name: user.name,
          email: user.email,
          role: user.role
        }
      }, status: :created

    else

      # Returns validation errors with HTTP 422
      # when the submitted information is invalid.
      render json: {
        errors: user.errors.full_messages
      }, status: :unprocessable_entity

    end
  end
end
