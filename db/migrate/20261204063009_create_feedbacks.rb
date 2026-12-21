
# Creates the feedbacks table for citizen feedback on resolved issues.
class CreateFeedbacks < ActiveRecord::Migration[8.1]
  def change
    create_table :feedbacks do |t|

      # Stores the citizen who submitted the feedback.
      t.references :user, null: false, foreign_key: true

      # Stores the issue being reviewed.
      # The unique index ensures each issue receives feedback only once.
      t.references :issue,
                   null: false,
                   foreign_key: true,
                   index: { unique: true }

      # Stores a required rating from 1 to 5.
      t.integer :rating, null: false

      # Stores an optional written comment.
      t.text :comment

      t.timestamps
    end
  end
end
