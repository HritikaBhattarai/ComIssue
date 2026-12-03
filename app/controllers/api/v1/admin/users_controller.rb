
# Admin::UsersController handles account management
# for users in the ComIssue system.
class Api::V1::Admin::UsersController < Api::BaseController

  # Allow only Admin users to access this controller.
  before_action -> { authorize_role!("admin") }

  # GET /api/v1/admin/users
  # Retrieves all registered users.
  def index

    users = User.order(:id)

    render json: {
      message: "Users retrieved successfully!",
      total_users: users.count,
      user_counts: {
        citizens: users.where(role: "citizen").count,
        admins: users.where(role: "admin").count,
        department_managers: users.where(role: "department_manager").count,
        department_staff: users.where(role: "department_staff").count
      },
      users: users.map do |user|
        {
          id: user.id,
          name: user.name,
          email: user.email,
          role: user.role,
          department_id: user.department_id,
          currently_logged_in: user.auth_token_digest.present? &&
            user.token_expires_at.present? &&
            user.token_expires_at > Time.current
        }
      end
    }, status: :ok

  end

  # POST /api/v1/admin/users
  # Allows an Admin to create a Manager or Staff account.
  def create

    user = User.new(user_params)

    if user.save
      render json: {
        message: "User account created successfully!",
        user: {
          id: user.id,
          name: user.name,
          email: user.email,
          role: user.role,
          department_id: user.department_id
        }
      }, status: :created

    else
      render json: {
        errors: user.errors.full_messages
      }, status: :unprocessable_entity
    end

  end

  private

  # Permit only the attributes required for creating a user.
  def user_params

    params.permit(
      :name,
      :email,
      :password,
      :department_id,
      :role
    ).tap do |user|

      # Allow only Department Manager and Department Staff roles.
      user[:role] = nil unless %w[department_manager department_staff].include?(user[:role])

    end
  end

end
