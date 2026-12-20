class CreateAuthenticationTables < ActiveRecord::Migration[8.1]
  def change
    create_authentication_table(:accounts)
    create_authentication_table(:administrators)
  end

  private

  def create_authentication_table(table)
    create_table table, id: :uuid do |t|
      t.string :email, null: false, index: { unique: true }
      t.string :encrypted_password, null: false
      t.integer :failed_attempts, null: false, default: 0
      t.datetime :locked_at
      t.timestamps
    end
  end
end
