
# Represents feedback submitted by a citizen about a resolved issue.
class Feedback < ApplicationRecord

  # Associates feedback with the citizen who submitted it.
  belongs_to :user

  # Associates feedback with the issue being reviewed.
  belongs_to :issue

  # Ensures a rating is provided and is a whole number from 1 to 5.
  validates :rating,
            presence: true,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 1,
              less_than_or_equal_to: 5
            }

  # Ensures an issue receives feedback only once.
  validates :issue_id, uniqueness: true

  # Checks that feedback is submitted only for resolved issues
  # and by the citizen who originally reported the issue.
  validate :issue_must_be_resolved
  validate :user_must_own_issue

  private

  # Prevents feedback on issues that are not yet resolved.
  def issue_must_be_resolved
    if issue.present? && issue.status != "resolved"
      errors.add(:issue, "must be resolved before feedback can be submitted")
    end
  end

  # Ensures the feedback author is the original issue reporter.
  def user_must_own_issue
    if issue.present? && user.present? && issue.user_id != user_id
      errors.add(:user, "must be the citizen who reported the issue")
    end
  end
end
