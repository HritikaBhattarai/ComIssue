class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :role, null: false, default: "citizen"

      t.timestamps
    end

    add_index :users, :email, unique: true

    add_check_constraint :users,
      "role IN ('citizen', 'admin', 'department_manager', 'department_staff')",
      name: "users_role_check"
  end
end