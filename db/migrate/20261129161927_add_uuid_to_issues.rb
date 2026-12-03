class AddUuidToIssues < ActiveRecord::Migration[8.1]
  def change
    # Adds a UUID to every issue, including existing records.
    add_column :issues, :uuid, :uuid,
               default: -> { "gen_random_uuid()" },
               null: false

    # Ensures every issue has a unique UUID.
    add_index :issues, :uuid, unique: true
  end
end