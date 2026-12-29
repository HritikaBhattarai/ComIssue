
# Represents an issue reported by a Citizen.
class Issue < ApplicationRecord

  # Defines the relationship with the Citizen who reported the issue.
  belongs_to :user

  # Defines the optional Department responsible for the issue.
  belongs_to :department, optional: true

  # Defines the optional Staff member assigned to the issue.
  belongs_to :assigned_staff,
             class_name: "User",
             optional: true

  # Allows each issue to have only one feedback record.
  # Deletes the associated feedback if the issue is deleted.
  has_one :feedback, dependent: :destroy          

  # Allows each issue to have one uploaded photo.
  has_one_attached :photo
  # Automatically generates a UUID before creating a new issue.
  before_validation :generate_uuid, on: :create

  # Ensures required issue information is provided.
  validates :title, presence: true
  validates :description, presence: true
  validates :category, presence: true

  # Allows only the four supported priority levels.
    validates :priority, inclusion: {
    in: %w[low medium high urgent],
    message: "must be low, medium, high, or urgent"
  }

  # Allows only the supported issue progress statuses.
  validates :status, inclusion: {
  in: %w[reported in_progress resolved],
  message: "must be reported, in_progress, or resolved"
}

  # Ensures every issue has a unique UUID.
  validates :uuid, presence: true, uniqueness: true

  # Checks whether the assigned Department exists.
  validate :department_must_exist

  private

  # Generates a unique UUID for each new issue.
  def generate_uuid
    self.uuid ||= SecureRandom.uuid
  end

  # Prevents assigning an issue to a non-existent Department.
  def department_must_exist
    if department_id.present? && !Department.exists?(id: department_id)
      errors.add(:department_id, "must refer to an existing department")
    end
  end

end
