
# Handles issue management requests made by Department Staff.
class Api::V1::Staff::IssuesController < Api::BaseController

  # Allows only Department Staff to access these actions.
  before_action -> { authorize_role!("department_staff") }

  # Finds an issue assigned to the logged-in Staff member.
  before_action :set_issue, only: [:show, :update]


  # GET /api/v1/staff/issues
  # Retrieves all issues assigned to the logged-in Staff member.
  def index

    # Fetches only issues assigned to the current Staff member.
    issues = @current_user.assigned_issues.order(created_at: :desc)

    # Returns the assigned issues and their details.
    render json: {
      message: "Assigned issues retrieved successfully!",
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
          department_id: issue.department_id,
          created_at: issue.created_at
        }
      end
    }, status: :ok
  end


  # GET /api/v1/staff/issues/:id
  # Displays details of one issue assigned to the logged-in Staff member.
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
        created_at: @issue.created_at
      }
    }, status: :ok
  end


  # PATCH /api/v1/staff/issues/:id
  # Allows Staff to update the status of their assigned issue.
  def update

    # Updates the issue using only the permitted status field.
    if @issue.update(issue_params)

      # Returns the updated issue status.
      render json: {
        message: "Issue status updated successfully!",
        issue: {
          uuid: @issue.uuid,
          title: @issue.title,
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


  # Finds the issue by UUID only if it belongs to the logged-in Staff member.
  def set_issue

    @issue = @current_user.assigned_issues.find_by(uuid: params[:id])

    # Prevents Staff from accessing issues assigned to other users.
    unless @issue
      render json: {
        message: "Issue not found"
      }, status: :not_found
    end
  end


  # Permits Staff to update only the issue status.
  def issue_params
    params.permit(:status)
  end

end
