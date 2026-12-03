
# DepartmentsController handles department management APIs.
# Only Admin users are allowed to access these actions.
class Api::V1::Admin::DepartmentsController < Api::BaseController

  # Allow access only to users with the Admin role.
  before_action -> { authorize_role!("admin") }

  # Find the department before executing show, update, or destroy.
  before_action :set_department, only: [:show, :update, :destroy]


  # POST /api/v1/admin/departments
  # Creates a new department.
  def create

    # Create a new department using the permitted parameters.
    department = Department.new(department_params)

    # Save the department if the provided data is valid.
    if department.save
      render json: {
        message: "Department created successfully!",
        department: department
      }, status: :created

    # Return validation errors if the department cannot be saved.
    else
      render json: {
        errors: department.errors.full_messages
      }, status: :unprocessable_entity
    end
  end


  # GET /api/v1/admin/departments
  # Retrieves all departments ordered by name.
  def index

    # Fetch all departments from the database.
    departments = Department.order(:name)

    # Return the list of departments.
    render json: {
      message: "Departments retrieved successfully!",
      departments: departments
    }, status: :ok
  end


  # GET /api/v1/admin/departments/:id
  # Retrieves a single department using its ID.
  def show

    # Return the requested department.
    render json: {
      message: "Department retrieved successfully!",
      department: @department
    }, status: :ok
  end


  # PATCH /api/v1/admin/departments/:id
  # Updates an existing department.
  def update

    # Update the department using the permitted parameters.
    if @department.update(department_params)
      render json: {
        message: "Department updated successfully!",
        department: @department
      }, status: :ok

    # Return validation errors if the update fails.
    else
      render json: {
        errors: @department.errors.full_messages
      }, status: :unprocessable_entity
    end
  end


  # DELETE /api/v1/admin/departments/:id
  # Deletes an existing department.
  def destroy

    # Delete the requested department.
    @department.destroy

    # Return a success message.
    render json: {
      message: "Department deleted successfully!"
    }, status: :ok
  end


  private


  # Finds a department using the ID provided in the URL.
  def set_department

    # Search for the department in the database.
    @department = Department.find_by(id: params[:id])

    # Return 404 Not Found if the department does not exist.
    unless @department
      render json: {
        message: "Department not found"
      }, status: :not_found
    end
  end


  # Allows only the name and description parameters.
  # This prevents users from modifying unauthorized attributes.
  def department_params
    params.permit(:name, :description)
  end

end
