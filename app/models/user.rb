
# User model handles all user accounts in the ComIssue system.
# It supports Citizens, Admins, Department Managers, and Department Staff.
class User < ApplicationRecord

  # Provides password hashing and password authentication using BCrypt.
  has_secure_password


  # Associates a user with a department.
  # This is optional because Citizens and Admins may not belong to a department.
  belongs_to :department, optional: true

  # Issues reported by this user (Citizen).
has_many :reported_issues,
         class_name: "Issue",
         foreign_key: "user_id"

# Issues assigned to this user (Department Staff).
has_many :assigned_issues,
         class_name: "Issue",
         foreign_key: "assigned_staff_id"

# Stores feedback submitted by this citizen
has_many :feedbacks, dependent: :destroy


  # Ensures every user has a name.
  validates :name, presence: true


  # Validates the user's email address.
  # Email must be present, unique (case-insensitive), and correctly formatted.
  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }


  # Ensures passwords contain at least 8 characters.
  # This validation runs when a password is provided.
  validates :password,
            length: { minimum: 8 },
            if: -> { password.present? }


  # Restricts users to the four predefined roles in ComIssue.
  validates :role,
            inclusion: {
              in: %w[citizen admin department_manager department_staff]
            }


  # Runs a custom validation to ensure Managers and Staff
  # are assigned to a department.
  validate :department_required_for_staff_roles


  # Generates a secure password reset token.
  def generate_password_reset_token

    # Generate a random token using SecureRandom.
    token = SecureRandom.hex(32)

    # Store the SHA256 digest instead of the original token.
    # Also record when the password reset token was generated.
    update!(
      reset_password_token_digest: Digest::SHA256.hexdigest(token),
      reset_password_sent_at: Time.current
    )

    # Return the original token so it can be sent to the user.
    token
  end


  # Checks whether the password reset token is still valid.
  # A token is valid for 30 minutes after generation.
  def password_reset_token_valid?
    reset_password_sent_at.present? &&
      reset_password_sent_at > 30.minutes.ago
  end


  private


  # Custom validation requiring a department for Managers and Staff.
  def department_required_for_staff_roles

    # Check whether the user has a department-related role
    # but has not been assigned to any department.
    if %w[department_manager department_staff].include?(role) && department_id.nil?

      # Add a validation error if no department is assigned.
      errors.add(:department, "must be selected for managers and staff")
    end
  end

end
