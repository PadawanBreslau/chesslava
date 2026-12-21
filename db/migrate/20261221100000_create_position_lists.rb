class CreatePositionLists < ActiveRecord::Migration[8.1]
  def change
    create_table :position_lists, id: :uuid do |t|
      t.references :account, type: :uuid, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.string :description
      t.boolean :visible, null: false, default: true
      t.timestamps
    end
    add_index :position_lists, %i[account_id slug], unique: true

    create_join_table :position_lists, :positions, column_options: { type: :uuid } do |t|
      t.index %i[position_list_id position_id], unique: true, name: "index_position_lists_positions_uniqueness"
      t.index :position_id
    end
    add_foreign_key :position_lists_positions, :position_lists, on_delete: :cascade
    add_foreign_key :position_lists_positions, :positions, on_delete: :cascade
  end
end
