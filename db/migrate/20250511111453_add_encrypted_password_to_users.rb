class AddEncryptedPasswordToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :encrypted_password, :string
    add_index :users, :encrypted_password # Add this line
  end
end
