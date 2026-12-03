
# Handles issue management requests made by Admin.
class Api::V1::Admin::IssuesController < Api::BaseController

  # Allows only Admin users to access these actions.
  before_action -> { authorize_role!("admin") }


  # GET /api/v1/admin/issues
  # Retrieves all issues reported by Citizens.
  def index

    # Fetches all issues, displaying the newest reports first.
    issues = Issue.order(created_at: :desc)

    # Returns the total number of issues and their details.
    render json: {
      message: "All issues retrieved successfully!",
      total_issues: issues.count,
      issues: issues.map do |issue|
        {
          uuid: issue.uuid,
          title: issue.title,
          description: issue.description,
          category: issue.category,
          location: issue.location,
          latitude: issue.latitude,
          longitude: issue.longitude,
          status: issue.status,
          priority: issue.priority,
          user_id: issue.user_id,
          department_id: issue.department_id,
          assigned_staff_id: issue.assigned_staff_id,
          created_at: issue.created_at
        }
      end
    }, status: :ok

  end


  # GET /api/v1/admin/issues/:id
  # Displays the details of a specific issue using its UUID.
  def show

    # Finds the requested issue using its unique UUID.
    issue = Issue.find_by(uuid: params[:id])

    # Returns 404 if the requested issue does not exist.
    unless issue
      return render json: {
        message: "Issue not found"
      }, status: :not_found
    end

    # Returns the complete details of the selected issue.
    render json: {
      message: "Issue details retrieved successfully!",
      issue: {
        uuid: issue.uuid,
        title: issue.title,
        description: issue.description,
        category: issue.category,
        location: issue.location,
        latitude: issue.latitude,
        longitude: issue.longitude,
        status: issue.status,
        priority: issue.priority,
        user_id: issue.user_id,
        department_id: issue.department_id,
        assigned_staff_id: issue.assigned_staff_id,
        created_at: issue.created_at
      }
    }, status: :ok

  end


  # PATCH /api/v1/admin/issues/:id
  # Allows Admin to assign an issue to a Department and update its priority.
  def update

    # Finds the issue using its unique UUID.
    issue = Issue.find_by(uuid: params[:id])

    # Returns 404 if the issue does not exist.
    unless issue
      return render json: {
        message: "Issue not found"
      }, status: :not_found
    end

    # Updates the issue using only permitted Admin fields.
    if issue.update(issue_params)

      # Returns the updated issue details.
      render json: {
        message: "Issue updated successfully!",
        issue: {
          uuid: issue.uuid,
          title: issue.title,
          department_id: issue.department_id,
          priority: issue.priority,
          status: issue.status,
          assigned_staff_id: issue.assigned_staff_id
        }
      }, status: :ok

    else

      # Returns validation errors if the update fails.
      render json: {
        errors: issue.errors.full_messages
      }, status: :unprocessable_entity

    end

  end


  private

  # Permits only the fields Admin is allowed to update.
  def issue_params

    params.permit(
      :department_id,
      :priority
    )

  end

end
