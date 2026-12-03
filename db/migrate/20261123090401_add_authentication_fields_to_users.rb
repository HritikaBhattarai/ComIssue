class AddAuthenticationFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :auth_token_digest, :string
    add_column :users, :token_expires_at, :datetime
  end
end
