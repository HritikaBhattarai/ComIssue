
# BaseController is the parent controller for other API controllers.
# It contains common authentication and authorization methods.
class Api::BaseController < ActionController::API

  # Authenticate the user before executing any API action.
  before_action :authenticate_user!

  private

  # Checks whether the user is logged in using an authentication token.
  def authenticate_user!

    # Get the authentication token from the Authorization header.
    token = request.headers["Authorization"]&.split(" ")&.last

    # Return 401 Unauthorized if the token is missing.
    return render json: {
      message: "Authentication token is missing"
    }, status: :unauthorized if token.blank?

    # Hash the received token using SHA256 for secure database lookup.
    digest = Digest::SHA256.hexdigest(token)

    # Find the user associated with the hashed authentication token.
    @current_user = User.find_by(auth_token_digest: digest)

    # Check whether the user exists and whether the token is valid.
    # Reject the request if the token is missing an expiry time
    # or has already expired.
    if @current_user.nil? ||
   !@current_user.active? ||
   @current_user.token_expires_at.nil? ||
   @current_user.token_expires_at <= Time.current

      # Return 401 Unauthorized if the token is invalid or expired.
      render json: {
        message: "Invalid or expired token"
      }, status: :unauthorized
    end
  end

  # Checks whether the logged-in user has permission to access an action.
  # Pass the roles allowed to perform that action as arguments.
  def authorize_role!(*allowed_roles)

    # Check whether the current user's role is included
    # in the list of permitted roles.
    unless allowed_roles.include?(@current_user.role)

      # Return 403 Forbidden if the user does not have permission.
      render json: {
        message: "Access denied. You do not have permission."
      }, status: :forbidden
    end
  end

end
