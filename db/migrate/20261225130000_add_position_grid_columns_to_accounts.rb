class AddPositionGridColumnsToAccounts < ActiveRecord::Migration[8.1]
  def change
    add_column :accounts, :position_grid_columns, :integer, default: 4, null: false
  end
end
