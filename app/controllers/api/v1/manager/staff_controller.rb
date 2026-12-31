
# Handles staff information for the Department Manager.
class Api::V1::Manager::StaffController < Api::BaseController

  # Allows only Department Managers to access this controller.
  before_action -> { authorize_role!("department_manager") }

  # Retrieves staff members belonging to the Manager's Department.
  def index

    # Finds staff members in the logged-in Manager's Department.
    staff_members = User.where(
      department_id: @current_user.department_id,
      role: "department_staff"
    )

    # Returns staff information and workload counts.
    render json: {
      message: "Department staff retrieved successfully!",
      total_staff: staff_members.count,
      staff: staff_members.map do |staff|
        {
          id: staff.id,
          name: staff.name,
          email: staff.email,
          assigned_issues: staff.assigned_issues.count,
          completed_issues: staff.assigned_issues.where(
            status: "resolved"
          ).count
        }
      end
    }, status: :ok
  end

  # POST /api/v1/manager/staff
  # Creates a new Staff member in the Manager's Department.
  def create

    # Creates a Staff account using the submitted details.
    staff = User.new(
      name: params[:name],
      email: params[:email],
      password: params[:password],
      role: "department_staff",
      department_id: @current_user.department_id
    )

    # Validates and saves the new Staff account.
    if staff.save

      render json: {
        message: "Staff member created successfully!",
        staff: {
          id: staff.id,
          name: staff.name,
          email: staff.email,
          role: staff.role,
          department_id: staff.department_id
        }
      }, status: :created

    else

      # Returns validation errors if the account cannot be created.
      render json: {
        errors: staff.errors.full_messages
      }, status: :unprocessable_entity

    end
  end

end
