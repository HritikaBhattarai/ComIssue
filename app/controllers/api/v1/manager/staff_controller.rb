
# Handles staff information for the Department Manager.
class Api::V1::Manager::StaffController < Api::BaseController

  # Allows only Department Managers to access this controller.
  before_action -> { authorize_role!("department_manager") }

  # Retrieves staff members belonging to the Manager's Department.
  def index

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
          active: staff.active,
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

    staff = User.new(
      name: params[:name],
      email: params[:email],
      password: params[:password],
      role: "department_staff",
      department_id: @current_user.department_id
    )

    if staff.save

      render json: {
        message: "Staff member created successfully!",
        staff: {
          id: staff.id,
          name: staff.name,
          email: staff.email,
          role: staff.role,
          department_id: staff.department_id,
          active: staff.active
        }
      }, status: :created

    else

      render json: {
        errors: staff.errors.full_messages
      }, status: :unprocessable_entity

    end
  end

  # PATCH /api/v1/manager/staff/:id
  # Updates staff details or changes their active status.
  def update

    # Finds staff only within the Manager's Department.
    staff = User.find_by(
      id: params[:id],
      department_id: @current_user.department_id,
      role: "department_staff"
    )

    # Returns an error if the staff member does not exist.
    return render json: {
      message: "Staff member not found."
    }, status: :not_found if staff.nil?

    # Updates the staff member's name, email, or active status.
    if staff.update(staff_params)

      render json: {
        message: "Staff member updated successfully!",
        staff: {
          id: staff.id,
          name: staff.name,
          email: staff.email,
          active: staff.active
        }
      }, status: :ok

    else

      render json: {
        errors: staff.errors.full_messages
      }, status: :unprocessable_entity

    end
  end

  private

  # Allows only the permitted staff fields to be updated.
  def staff_params
    params.permit(:name, :email, :active)
  end

end
