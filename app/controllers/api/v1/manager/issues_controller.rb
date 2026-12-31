
# Handles issue management requests made by Department Managers.
class Api::V1::Manager::IssuesController < Api::BaseController

  # Allows only Department Managers to access these actions.
  before_action -> { authorize_role!("department_manager") }

  # Finds the requested issue within the Manager's Department.
  before_action :set_issue, only: [:show, :update]

  # GET /api/v1/manager/issues
  # Retrieves all issues assigned to the Manager's Department.
  def index
    issues = Issue.where(department_id: @current_user.department_id)
                  .order(created_at: :desc)

    render json: {
      message: "Department issues retrieved successfully!",
      total_issues: issues.count,
      issues: issues.map do |issue|
        {
          uuid: issue.uuid,
          title: issue.title,
          description: issue.description,
          category: issue.category,
          location: issue.location,
          status: issue.status,
          priority: issue.priority,
          assigned_staff_id: issue.assigned_staff_id,
          created_at: issue.created_at
        }
      end
    }, status: :ok
  end

  # GET /api/v1/manager/issues/:id
  # Displays a specific issue belonging to the Manager's Department.
  def show
    render json: {
      message: "Issue details retrieved successfully!",
      issue: {
        uuid: @issue.uuid,
        title: @issue.title,
        description: @issue.description,
        category: @issue.category,
        location: @issue.location,
        status: @issue.status,
        priority: @issue.priority,
        department_id: @issue.department_id,
        assigned_staff_id: @issue.assigned_staff_id,
        created_at: @issue.created_at
      }
    }, status: :ok
  end

  # PATCH /api/v1/manager/issues/:id
  # Assigns staff or updates the issue status.
  def update

    # Gets the Staff member ID submitted in the request.
    staff_id = issue_params[:assigned_staff_id]

    # Checks whether the selected user belongs to the Manager's Department.
    if staff_id.present?
      staff = User.find_by(
        id: staff_id,
        role: "department_staff",
        department_id: @current_user.department_id
      )

      # Rejects assignments to invalid Staff members.
      unless staff
        return render json: {
          message: "Invalid Staff member. Select Staff from your Department."
        }, status: :unprocessable_entity
      end
    end

    # Saves the submitted assignment or status change.
    if @issue.update(issue_params)

      render json: {
        message: "Issue updated successfully!",
        issue: {
          uuid: @issue.uuid,
          title: @issue.title,
          department_id: @issue.department_id,
          assigned_staff_id: @issue.assigned_staff_id,
          status: @issue.status
        }
      }, status: :ok

    else
      render json: {
        errors: @issue.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  private

  # Finds an issue using its UUID within the Manager's Department.
  def set_issue
    @issue = Issue.find_by(
      uuid: params[:id],
      department_id: @current_user.department_id
    )

    # Prevents Managers from accessing other Departments' issues.
    unless @issue
      render json: {
        message: "Issue not found"
      }, status: :not_found
    end
  end

  # Permits both staff assignment and status updates.
  def issue_params
    params.permit(:assigned_staff_id, :status)
  end

end
