class AddNoConfirmationNeededToAccounts < ActiveRecord::Migration[8.1]
  def change
    add_column :accounts, :no_confirmation_needed, :boolean, default: false, null: false
  end
end
