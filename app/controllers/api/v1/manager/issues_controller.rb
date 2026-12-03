
# Handles issue management requests made by Department Managers.
class Api::V1::Manager::IssuesController < Api::BaseController

  # Allows only Department Managers to access these actions.
  before_action -> { authorize_role!("department_manager") }

  # Finds the requested issue within the Manager's Department.
  before_action :set_issue, only: [:show, :update]


  # GET /api/v1/manager/issues
  # Retrieves all issues assigned to the logged-in Manager's Department.
  def index

    # Fetches only issues belonging to the Manager's Department.
    issues = Issue.where(department_id: @current_user.department_id)
                  .order(created_at: :desc)

    # Returns the department's issues and their details.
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

    # Returns the selected issue's details.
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
  # Assigns an issue to a Staff member in the same Department.
  def update

    # Gets the Staff member ID submitted in the request.
    staff_id = issue_params[:assigned_staff_id]

    # Checks whether the selected user is Staff in the Manager's Department.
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

    # Updates the issue with the selected Staff member.
    if @issue.update(issue_params)

      # Returns the updated issue details.
      render json: {
        message: "Staff assigned successfully!",
        issue: {
          uuid: @issue.uuid,
          title: @issue.title,
          department_id: @issue.department_id,
          assigned_staff_id: @issue.assigned_staff_id,
          status: @issue.status
        }
      }, status: :ok

    else

      # Returns validation errors if the update fails.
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


  # Permits only the Staff assignment field.
  def issue_params
    params.permit(:assigned_staff_id)
  end

end
