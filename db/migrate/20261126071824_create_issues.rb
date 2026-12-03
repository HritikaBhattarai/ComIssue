
class CreateIssues < ActiveRecord::Migration[8.1]
  def change
    create_table :issues do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.string :category, null: false

      t.string :location
      t.decimal :latitude, precision: 10, scale: 7
      t.decimal :longitude, precision: 10, scale: 7

      t.string :status, null: false, default: "reported"
      t.string :priority, null: false, default: "medium"

      t.references :user, null: false, foreign_key: true
      t.references :department, null: true, foreign_key: true
      t.references :assigned_staff, null: true,
                    foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
