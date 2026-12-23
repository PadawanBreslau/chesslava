class AddExternalIdToPositions < ActiveRecord::Migration[8.1]
  def change
    add_column :positions, :external_id, :string
    add_index :positions, :external_id, unique: true
  end
end
