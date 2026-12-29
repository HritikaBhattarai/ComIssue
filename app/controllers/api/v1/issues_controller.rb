
# Handles issue-related requests made by Citizens.
class Api::V1::IssuesController < Api::BaseController

  # Allows only Citizens to access these actions.
  before_action -> { authorize_role!("citizen") },
                only: [:create, :index, :show]

  # Finds the requested issue before displaying its details.
  before_action :set_issue, only: [:show]

  # POST /api/v1/issues
  # Creates a new issue reported by the logged-in Citizen.
  def create

    # Automatically associates the issue with the logged-in Citizen.
    issue = @current_user.reported_issues.new(issue_params)

    # Checks whether the issue is valid and saves it.
    if issue.save

      # Returns the newly created issue with its photo URL.
      render json: {
        message: "Issue reported successfully!",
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

          # Returns the photo URL if a photo was uploaded.
          photo_url: issue.photo.attached? ?
            rails_blob_path(issue.photo, only_path: true) : nil
        }
      }, status: :created

    else

      # Returns validation errors if saving fails.
      render json: {
        errors: issue.errors.full_messages
      }, status: :unprocessable_entity

    end
  end

  # GET /api/v1/issues
  # Retrieves all issues reported by the logged-in Citizen.
  def index

    # Fetches only the issues belonging to the current Citizen.
    issues = @current_user.reported_issues.order(created_at: :desc)

    # Returns the total number of issues and their details.
    render json: {
      message: "Issues retrieved successfully!",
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
          department_id: issue.department_id,
          assigned_staff_id: issue.assigned_staff_id,
          created_at: issue.created_at,

          # Returns the photo URL if the issue has an attachment.
          photo_url: issue.photo.attached? ?
            rails_blob_path(issue.photo, only_path: true) : nil
        }
      end
    }, status: :ok
  end

  # GET /api/v1/issues/:id
  # Displays the details of one issue reported by the logged-in Citizen.
  def show

    # Returns the selected issue's details using its UUID.
    render json: {
      message: "Issue details retrieved successfully!",
      issue: {
        uuid: @issue.uuid,
        title: @issue.title,
        description: @issue.description,
        category: @issue.category,
        location: @issue.location,
        latitude: @issue.latitude,
        longitude: @issue.longitude,
        status: @issue.status,
        priority: @issue.priority,
        department_id: @issue.department_id,
        assigned_staff_id: @issue.assigned_staff_id,
        created_at: @issue.created_at,

        # Returns the photo URL if the issue has an attachment.
        photo_url: @issue.photo.attached? ?
          rails_blob_path(@issue.photo, only_path: true) : nil
      }
    }, status: :ok
  end

  private

  # Finds an issue using its UUID only among issues reported by the logged-in Citizen.
  # This prevents Citizens from viewing another Citizen's issues.
  def set_issue
    @issue = @current_user.reported_issues.find_by(uuid: params[:id])

    # Returns 404 if the issue does not exist or belongs to someone else.
    unless @issue
      render json: {
        message: "Issue not found"
      }, status: :not_found
    end
  end

  # Permits only the fields a Citizen can submit.
  # Citizens cannot set their own user, department, staff, status, or priority.
  def issue_params
    params.permit(
      :title,
      :description,
      :category,
      :location,
      :latitude,
      :longitude,
      :photo
    )
  end

end
